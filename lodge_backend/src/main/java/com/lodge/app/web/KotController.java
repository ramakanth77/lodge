package com.lodge.app.web;

import com.lodge.app.model.*;
import com.lodge.app.repo.*;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;

@RestController
@RequestMapping("/api/bookings/{bookingId}/kot")
@CrossOrigin
public class KotController {
    private final BookingRepository bookings;
    private final KotOrderRepository kotOrders;
    private final PaymentRepository payments;

    public KotController(BookingRepository bookings, KotOrderRepository kotOrders, PaymentRepository payments) {
        this.bookings = bookings;
        this.kotOrders = kotOrders;
        this.payments = payments;
    }

    @GetMapping
    public List<KotOrder> list(@PathVariable Long bookingId) {
        return kotOrders.findByBookingIdOrderByCreatedAtDesc(bookingId);
    }

    @PostMapping
    @Transactional
    public KotOrder create(@PathVariable Long bookingId, @RequestBody KotRequest request) {
        Booking booking = bookings.findById(bookingId).orElseThrow();
        KotOrder order = new KotOrder();
        order.setBooking(booking);
        order.setPaidNow(request.paidNow);
        order.setStatus(request.paidNow ? KotStatus.PAID : KotStatus.ADDED_TO_CHECKOUT);

        BigDecimal total = BigDecimal.ZERO;
        for (KotItemRequest itemRequest : request.items) {
            BigDecimal price = itemRequest.price == null ? BigDecimal.ZERO : itemRequest.price;
            int quantity = Math.max(1, itemRequest.quantity);
            BigDecimal lineTotal = price.multiply(BigDecimal.valueOf(quantity));
            KotItem item = new KotItem();
            item.setKotOrder(order);
            item.setItemName(itemRequest.itemName);
            item.setPrice(price);
            item.setQuantity(quantity);
            item.setLineTotal(lineTotal);
            order.getItems().add(item);
            total = total.add(lineTotal);
        }

        order.setTotalAmount(total);
        booking.setExtraCharges(booking.getExtraCharges().add(total));
        booking.setTotalAmount(booking.getTotalAmount().add(total));
        if (request.paidNow && total.compareTo(BigDecimal.ZERO) > 0) {
            Payment payment = new Payment();
            payment.setBooking(booking);
            payment.setAmount(total);
            payment.setMode(parseMode(request.paymentMode));
            payment.setNote("KOT paid now");
            payments.save(payment);
            booking.setPaidAmount(booking.getPaidAmount().add(total));
        }
        booking.setBalanceAmount(booking.getTotalAmount().subtract(booking.getPaidAmount()).max(BigDecimal.ZERO));
        bookings.save(booking);
        return kotOrders.save(order);
    }

    private PaymentMode parseMode(String mode) {
        try {
            return PaymentMode.valueOf((mode == null ? "CASH" : mode).toUpperCase());
        } catch (IllegalArgumentException ex) {
            return PaymentMode.CASH;
        }
    }
}
