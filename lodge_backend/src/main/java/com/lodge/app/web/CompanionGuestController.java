package com.lodge.app.web;

import com.lodge.app.model.*;
import com.lodge.app.repo.*;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/bookings/{bookingId}/companions")
@CrossOrigin
public class CompanionGuestController {
    private final BookingRepository bookings;
    private final CompanionGuestRepository companions;

    public CompanionGuestController(BookingRepository bookings, CompanionGuestRepository companions) {
        this.bookings = bookings;
        this.companions = companions;
    }

    @GetMapping
    public List<CompanionGuest> list(@PathVariable Long bookingId) {
        return companions.findByBookingIdOrderByIdAsc(bookingId);
    }

    @PostMapping
    public CompanionGuest add(@PathVariable Long bookingId, @RequestBody CompanionGuestRequest request) {
        Booking booking = bookings.findById(bookingId).orElseThrow();
        CompanionGuest guest = new CompanionGuest();
        guest.setBooking(booking);
        guest.setName(request.name);
        guest.setMobile(request.mobile);
        guest.setNationality(request.nationality);
        guest.setCountry(request.country);
        guest.setIdProofType(request.idProofType);
        guest.setIdProofNumber(request.idProofNumber);
        guest.setIdProofFrontPath(request.idProofFrontPath);
        guest.setIdProofBackPath(request.idProofBackPath);
        guest.setSignaturePath(request.signaturePath);
        guest.setAddress(request.address);
        return companions.save(guest);
    }
}
