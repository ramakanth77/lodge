package com.lodge.app.web;

import com.lodge.app.model.*;
import com.lodge.app.repo.*;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@RestController
@RequestMapping("/api/reservations")
@CrossOrigin
public class ReservationController {
    private final ReservationRepository reservations;
    private final RoomRepository rooms;
    private final BookingRepository bookings;
    private final PaymentRepository payments;

    public ReservationController(ReservationRepository reservations, RoomRepository rooms, BookingRepository bookings, PaymentRepository payments) {
        this.reservations = reservations;
        this.rooms = rooms;
        this.bookings = bookings;
        this.payments = payments;
    }

    @GetMapping
    public List<Reservation> active() {
        return reservations.findByStatusOrderByReservedFromAsc(ReservationStatus.RESERVED);
    }

    @PostMapping
    @Transactional
    public Reservation create(@RequestBody ReservationRequest request) {
        Room room = rooms.findById(request.roomId).orElseThrow();
        LocalDateTime reservedFrom = request.reservedFrom == null ? LocalDateTime.now() : request.reservedFrom;
        LocalDateTime reservedTo = request.reservedTo == null ? LocalDateTime.now().plusDays(1) : request.reservedTo;
        boolean hasOpenOverlap = bookings.findByStatusOrderByCheckInAtDesc(BookingStatus.OPEN)
            .stream()
            .filter(booking -> booking.getRoom().getId().equals(room.getId()))
            .anyMatch(booking -> overlaps(reservedFrom, reservedTo, booking.getCheckInAt(), booking.getExpectedCheckoutAt()));
        if (hasOpenOverlap) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Room is already booked for this date range");
        }
        Guest guest = new Guest();
        guest.setName(request.guestName);
        guest.setMobile(request.mobile);
        guest.setEmail(request.email);
        guest.setNationality(request.nationality);
        guest.setCountry(request.country);
        guest.setIdProofType(request.idProofType);
        guest.setIdProofNumber(request.idProofNumber);
        guest.setAddress(request.address);

        Reservation reservation = new Reservation();
        reservation.setRoom(room);
        reservation.setGuest(guest);
        reservation.setEmail(request.email);
        reservation.setSource(parseSource(request.source));
        reservation.setSourceBookingId(request.sourceBookingId);
        reservation.setReservedFrom(reservedFrom);
        reservation.setReservedTo(reservedTo);
        reservation.setRoomRent(request.roomRent == null ? room.getDailyRent() : request.roomRent);
        reservation.setAdvancePaid(nullToZero(request.advancePaid));
        reservation.setNote(request.note);

        if (room.getStatus() != RoomStatus.OCCUPIED) {
            room.setStatus(RoomStatus.RESERVED);
            rooms.save(room);
        }
        return reservations.save(reservation);
    }

    @PostMapping("/{id}/send-confirmation")
    public Reservation sendConfirmation(@PathVariable Long id) {
        Reservation reservation = reservations.findById(id).orElseThrow();
        reservation.setConfirmationSent(true);
        return reservations.save(reservation);
    }

    @PostMapping("/{id}/cancel")
    @Transactional
    public Reservation cancel(@PathVariable Long id) {
        Reservation reservation = reservations.findById(id).orElseThrow();
        reservation.setStatus(ReservationStatus.CANCELLED);
        freeRoomIfNoOpenBooking(reservation.getRoom());
        return reservations.save(reservation);
    }

    @PostMapping("/{id}/no-show")
    @Transactional
    public Reservation noShow(@PathVariable Long id) {
        Reservation reservation = reservations.findById(id).orElseThrow();
        reservation.setStatus(ReservationStatus.NO_SHOW);
        freeRoomIfNoOpenBooking(reservation.getRoom());
        return reservations.save(reservation);
    }

    @PostMapping("/{id}/check-in")
    @Transactional
    public Booking checkIn(@PathVariable Long id) {
        Reservation reservation = reservations.findById(id).orElseThrow();
        if (reservation.getStatus() != ReservationStatus.RESERVED) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Reservation is not active");
        }
        Room room = reservation.getRoom();
        if (room.getStatus() == RoomStatus.OCCUPIED) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Room is occupied");
        }

        Booking booking = new Booking();
        booking.setRoom(room);
        booking.setGuest(reservation.getGuest());
        booking.setStatus(BookingStatus.OPEN);
        booking.setCheckInAt(LocalDateTime.now());
        booking.setExpectedCheckoutAt(reservation.getReservedTo());
        booking.setRoomRent(reservation.getRoomRent());
        booking.setAdvancePaid(reservation.getAdvancePaid());
        booking.setPaidAmount(reservation.getAdvancePaid());
        booking.setTotalAmount(reservation.getRoomRent());
        booking.setBalanceAmount(reservation.getRoomRent().subtract(reservation.getAdvancePaid()).max(BigDecimal.ZERO));

        room.setStatus(RoomStatus.OCCUPIED);
        rooms.save(room);
        Booking saved = bookings.save(booking);
        if (reservation.getAdvancePaid().compareTo(BigDecimal.ZERO) > 0) {
            Payment payment = new Payment();
            payment.setBooking(saved);
            payment.setAmount(reservation.getAdvancePaid());
            payment.setMode(PaymentMode.CASH);
            payment.setNote("Reservation advance");
            payments.save(payment);
        }
        reservation.setStatus(ReservationStatus.CHECKED_IN);
        reservations.save(reservation);
        return saved;
    }

    private void freeRoomIfNoOpenBooking(Room room) {
        boolean hasOpenBooking = bookings.findByStatusOrderByCheckInAtDesc(BookingStatus.OPEN)
            .stream()
            .anyMatch(booking -> booking.getRoom().getId().equals(room.getId()));
        if (!hasOpenBooking) {
            room.setStatus(RoomStatus.AVAILABLE);
            rooms.save(room);
        }
    }

    private BookingSource parseSource(String source) {
        try {
            return BookingSource.valueOf((source == null ? "PHONE" : source).toUpperCase());
        } catch (IllegalArgumentException ex) {
            return BookingSource.OTHER;
        }
    }

    private BigDecimal nullToZero(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }

    private boolean overlaps(LocalDateTime requestedFrom, LocalDateTime requestedTo, LocalDateTime existingFrom, LocalDateTime existingTo) {
        LocalDateTime end = existingTo == null ? existingFrom.plusDays(1) : existingTo;
        return requestedFrom.isBefore(end) && requestedTo.isAfter(existingFrom);
    }
}
