package com.lodge.app.web;

import com.lodge.app.model.*;
import com.lodge.app.repo.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

@RestController
@RequestMapping("/api/bookings")
@CrossOrigin
public class BookingController {
    private final BookingRepository bookings;
    private final RoomRepository rooms;
    private final PaymentRepository payments;
    private final ExtraChargeRepository extraCharges;

    public BookingController(BookingRepository bookings, RoomRepository rooms, PaymentRepository payments, ExtraChargeRepository extraCharges) {
        this.bookings = bookings;
        this.rooms = rooms;
        this.payments = payments;
        this.extraCharges = extraCharges;
    }

    @GetMapping("/open")
    public List<Booking> open() {
        return bookings.findByStatusOrderByCheckInAtDesc(BookingStatus.OPEN);
    }

    @GetMapping("/{id}/bill")
    public java.util.Map<String, Object> bill(@PathVariable Long id) {
        Booking booking = bookings.findById(id).orElseThrow();
        return java.util.Map.of(
            "booking", booking,
            "extraTotal", extraCharges.totalForBooking(id),
            "days", Math.max(1, ChronoUnit.DAYS.between(booking.getCheckInAt().toLocalDate(), LocalDateTime.now().toLocalDate()) + 1),
            "printTitle", "LODGE BILL"
        );
    }

    @PostMapping("/check-in")
    @Transactional
    public Booking checkIn(@RequestBody CheckInRequest request) {
        Room room = rooms.findById(request.roomId).orElseThrow();
        if (room.getStatus() != RoomStatus.AVAILABLE) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Room is already occupied or not available");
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
        guest.setMaskedAadhaar(request.maskedAadhaar);
        guest.setGender(request.gender);
        guest.setDateOfBirth(request.dateOfBirth);
        guest.setAadhaarVerified(request.aadhaarVerified);
        guest.setAadhaarFrontPath(request.aadhaarFrontPath);
        guest.setAadhaarBackPath(request.aadhaarBackPath);

        Booking booking = new Booking();
        booking.setRoom(room);
        booking.setGuest(guest);
        booking.setStatus(BookingStatus.OPEN);
        booking.setCheckInAt(LocalDateTime.now());
        booking.setExpectedCheckoutAt(request.expectedCheckoutAt);
        booking.setSource(parseSource(request.source));
        booking.setSourceBookingId(request.sourceBookingId);
        booking.setAgentName(request.agentName);
        booking.setAgentCommission(nullToZero(request.agentCommission));
        booking.setGuestGstNumber(request.guestGstNumber);
        booking.setGuestCompanyName(request.guestCompanyName);
        booking.setCheckInSignaturePath(request.checkInSignaturePath);
        booking.setComplimentaryBreakfast(request.complimentaryBreakfast);
        booking.setWakeUpCallAt(request.wakeUpCallAt);
        booking.setTariffNote(request.tariffNote);
        booking.setRoomRent(request.roomRent == null ? room.getDailyRent() : request.roomRent);
        booking.setAdvancePaid(nullToZero(request.advancePaid));
        booking.setPaidAmount(nullToZero(request.advancePaid));
        booking.setDiscount(nullToZero(request.discount));
        booking.setTotalAmount(booking.getRoomRent().subtract(booking.getDiscount()).max(BigDecimal.ZERO));
        booking.setBalanceAmount(booking.getTotalAmount().subtract(booking.getPaidAmount()).max(BigDecimal.ZERO));

        room.setStatus(RoomStatus.OCCUPIED);
        rooms.save(room);
        Booking saved = bookings.save(booking);
        if (booking.getAdvancePaid().compareTo(BigDecimal.ZERO) > 0) {
            Payment payment = new Payment();
            payment.setBooking(saved);
            payment.setAmount(booking.getAdvancePaid());
            payment.setMode(PaymentMode.CASH);
            payment.setNote("Advance payment");
            payments.save(payment);
        }
        return saved;
    }

    @PutMapping("/{id}")
    public Booking update(@PathVariable Long id, @RequestBody BookingUpdateRequest request) {
        Booking booking = bookings.findById(id).orElseThrow();
        Guest guest = booking.getGuest();
        if (request.guestName != null) guest.setName(request.guestName);
        if (request.mobile != null) guest.setMobile(request.mobile);
        if (request.email != null) guest.setEmail(request.email);
        if (request.nationality != null) guest.setNationality(request.nationality);
        if (request.country != null) guest.setCountry(request.country);
        if (request.idProofType != null) guest.setIdProofType(request.idProofType);
        if (request.idProofNumber != null) guest.setIdProofNumber(request.idProofNumber);
        if (request.address != null) guest.setAddress(request.address);
        if (request.source != null) booking.setSource(parseSource(request.source));
        if (request.sourceBookingId != null) booking.setSourceBookingId(request.sourceBookingId);
        if (request.agentName != null) booking.setAgentName(request.agentName);
        if (request.agentCommission != null) booking.setAgentCommission(request.agentCommission);
        if (request.guestGstNumber != null) booking.setGuestGstNumber(request.guestGstNumber);
        if (request.guestCompanyName != null) booking.setGuestCompanyName(request.guestCompanyName);
        if (request.checkInSignaturePath != null) booking.setCheckInSignaturePath(request.checkInSignaturePath);
        if (request.complimentaryBreakfast != null) booking.setComplimentaryBreakfast(request.complimentaryBreakfast);
        if (request.tariffNote != null) booking.setTariffNote(request.tariffNote);
        if (request.wakeUpCallAt != null) booking.setWakeUpCallAt(request.wakeUpCallAt);
        return bookings.save(booking);
    }

    @PostMapping("/{id}/shift-room")
    @Transactional
    public Booking shiftRoom(@PathVariable Long id, @RequestBody RoomShiftRequest request) {
        Booking booking = bookings.findById(id).orElseThrow();
        Room oldRoom = booking.getRoom();
        Room newRoom = rooms.findById(request.newRoomId).orElseThrow();
        if (newRoom.getStatus() != RoomStatus.AVAILABLE && newRoom.getStatus() != RoomStatus.RESERVED) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "New room is not available");
        }
        oldRoom.setStatus(RoomStatus.CLEANING);
        newRoom.setStatus(RoomStatus.OCCUPIED);
        booking.setRoom(newRoom);
        if (request.newRoomRent != null) {
            booking.setRoomRent(request.newRoomRent);
            booking.setTotalAmount(request.newRoomRent.add(booking.getExtraCharges()).add(booking.getTax()).subtract(booking.getDiscount()).max(BigDecimal.ZERO));
            booking.setBalanceAmount(booking.getTotalAmount().subtract(booking.getPaidAmount()).max(BigDecimal.ZERO));
        }
        rooms.save(oldRoom);
        rooms.save(newRoom);
        return bookings.save(booking);
    }

    @PostMapping("/{id}/payment")
    public Booking payment(@PathVariable Long id, @RequestBody PaymentRequest request) {
        Booking booking = bookings.findById(id).orElseThrow();
        BigDecimal amount = nullToZero(request.amount);
        Payment payment = new Payment();
        payment.setBooking(booking);
        payment.setAmount(amount);
        payment.setMode(PaymentMode.valueOf((request.mode == null ? "CASH" : request.mode).toUpperCase()));
        payment.setNote(request.note);
        payments.save(payment);

        booking.setPaidAmount(booking.getPaidAmount().add(amount));
        booking.setBalanceAmount(booking.getTotalAmount().subtract(booking.getPaidAmount()).max(BigDecimal.ZERO));
        return bookings.save(booking);
    }

    @PostMapping("/{id}/extra-charge")
    public Booking extraCharge(@PathVariable Long id, @RequestBody ExtraChargeRequest request) {
        Booking booking = bookings.findById(id).orElseThrow();
        ExtraCharge extra = new ExtraCharge();
        extra.setBooking(booking);
        extra.setDescription(request.description);
        extra.setAmount(nullToZero(request.amount));
        extraCharges.save(extra);

        booking.setExtraCharges(booking.getExtraCharges().add(extra.getAmount()));
        booking.setTotalAmount(booking.getTotalAmount().add(extra.getAmount()));
        booking.setBalanceAmount(booking.getTotalAmount().subtract(booking.getPaidAmount()).max(BigDecimal.ZERO));
        return bookings.save(booking);
    }

    @PostMapping("/{id}/checkout")
    public Booking checkout(@PathVariable Long id, @RequestBody CheckoutRequest request) {
        Booking booking = bookings.findById(id).orElseThrow();
        LocalDateTime checkoutAt = LocalDateTime.now();
        long days = Math.max(1, ChronoUnit.DAYS.between(booking.getCheckInAt().toLocalDate(), checkoutAt.toLocalDate()) + 1);
        BigDecimal roomTotal = booking.getRoomRent().multiply(BigDecimal.valueOf(days));
        BigDecimal total = roomTotal.add(booking.getExtraCharges()).add(nullToZero(request.tax)).subtract(nullToZero(request.discount)).max(BigDecimal.ZERO);
        BigDecimal finalPayment = nullToZero(request.finalPayment);

        if (finalPayment.compareTo(BigDecimal.ZERO) > 0) {
            Payment payment = new Payment();
            payment.setBooking(booking);
            payment.setAmount(finalPayment);
            payment.setMode(PaymentMode.valueOf((request.paymentMode == null ? "CASH" : request.paymentMode).toUpperCase()));
            payment.setNote("Checkout payment");
            payments.save(payment);
        }

        booking.setCheckoutAt(checkoutAt);
        booking.setDiscount(nullToZero(request.discount));
        booking.setTax(nullToZero(request.tax));
        booking.setTotalAmount(total);
        booking.setPaidAmount(booking.getPaidAmount().add(finalPayment));
        booking.setBalanceAmount(total.subtract(booking.getPaidAmount()).max(BigDecimal.ZERO));
        booking.setStatus(BookingStatus.CHECKED_OUT);
        booking.getRoom().setStatus(RoomStatus.CLEANING);
        rooms.save(booking.getRoom());
        return bookings.save(booking);
    }

    private BigDecimal nullToZero(BigDecimal value) {
        return value == null ? BigDecimal.ZERO : value;
    }

    private BookingSource parseSource(String source) {
        try {
            return BookingSource.valueOf((source == null ? "WALK_IN" : source).toUpperCase());
        } catch (IllegalArgumentException ex) {
            return BookingSource.OTHER;
        }
    }
}
