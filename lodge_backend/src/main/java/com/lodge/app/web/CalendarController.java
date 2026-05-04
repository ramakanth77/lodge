package com.lodge.app.web;

import com.lodge.app.model.*;
import com.lodge.app.repo.*;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.*;

@RestController
@RequestMapping("/api/calendar")
@CrossOrigin
public class CalendarController {
    private final RoomRepository rooms;
    private final BookingRepository bookings;
    private final ReservationRepository reservations;

    public CalendarController(RoomRepository rooms, BookingRepository bookings, ReservationRepository reservations) {
        this.rooms = rooms;
        this.bookings = bookings;
        this.reservations = reservations;
    }

    @GetMapping
    public List<Map<String, Object>> byDate(@RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        List<Booking> openBookings = bookings.findByStatusOrderByCheckInAtDesc(BookingStatus.OPEN);
        List<Reservation> activeReservations = reservations.findByStatusOrderByReservedFromAsc(ReservationStatus.RESERVED);
        List<Map<String, Object>> rows = new ArrayList<>();
        for (Room room : rooms.findAll()) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("room", room);
            Booking booking = openBookings.stream()
                .filter(b -> b.getRoom().getId().equals(room.getId()))
                .filter(b -> overlaps(date, b.getCheckInAt().toLocalDate(), safeDate(b.getExpectedCheckoutAt(), date)))
                .findFirst()
                .orElse(null);
            Reservation reservation = activeReservations.stream()
                .filter(r -> r.getRoom().getId().equals(room.getId()))
                .filter(r -> overlaps(date, r.getReservedFrom().toLocalDate(), r.getReservedTo().toLocalDate()))
                .findFirst()
                .orElse(null);
            if (booking != null) {
                row.put("calendarStatus", "BOOKED");
                row.put("booking", booking);
            } else if (reservation != null) {
                row.put("calendarStatus", "RESERVED");
                row.put("reservation", reservation);
            } else {
                row.put("calendarStatus", "AVAILABLE");
            }
            rows.add(row);
        }
        return rows;
    }

    private boolean overlaps(LocalDate date, LocalDate from, LocalDate to) {
        return !date.isBefore(from) && !date.isAfter(to);
    }

    private LocalDate safeDate(java.time.LocalDateTime value, LocalDate fallback) {
        return value == null ? fallback : value.toLocalDate();
    }
}
