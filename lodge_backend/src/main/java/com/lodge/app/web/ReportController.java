package com.lodge.app.web;

import com.lodge.app.model.PaymentMode;
import com.lodge.app.model.RoomStatus;
import com.lodge.app.repo.BookingRepository;
import com.lodge.app.repo.ExpenseRepository;
import com.lodge.app.repo.PaymentRepository;
import com.lodge.app.repo.RoomRepository;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/reports")
@CrossOrigin
public class ReportController {
    private final RoomRepository rooms;
    private final BookingRepository bookings;
    private final PaymentRepository payments;
    private final ExpenseRepository expenses;

    public ReportController(RoomRepository rooms, BookingRepository bookings, PaymentRepository payments, ExpenseRepository expenses) {
        this.rooms = rooms;
        this.bookings = bookings;
        this.payments = payments;
        this.expenses = expenses;
    }

    @GetMapping("/today")
    public Map<String, Object> today() {
        var start = LocalDate.now().atStartOfDay();
        var end = LocalDate.now().plusDays(1).atStartOfDay().minusNanos(1);
        var monthStart = LocalDate.now().withDayOfMonth(1).atStartOfDay();
        var monthEnd = LocalDate.now().plusDays(1).atStartOfDay().minusNanos(1);
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("todayCollection", payments.totalBetween(start, end));
        data.put("cashCollection", payments.totalByMode(PaymentMode.CASH, start, end));
        data.put("upiCollection", payments.totalByMode(PaymentMode.UPI, start, end));
        data.put("checkedOutSales", bookings.checkedOutTotal(start, end));
        data.put("todayExpenses", expenses.totalBetween(start, end));
        data.put("monthlyIncome", payments.totalForMonth(monthStart, monthEnd));
        data.put("pendingPayments", bookings.pendingTotal());
        data.put("occupiedRooms", rooms.countByStatus(RoomStatus.OCCUPIED));
        data.put("vacantRooms", rooms.countByStatus(RoomStatus.AVAILABLE));
        data.put("cleaningRooms", rooms.countByStatus(RoomStatus.CLEANING));
        data.put("reservedRooms", rooms.countByStatus(RoomStatus.RESERVED));
        data.put("roomRevenue", bookings.roomRevenue());
        return data;
    }
}
