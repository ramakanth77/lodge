package com.lodge.app.repo;

import com.lodge.app.model.Payment;
import com.lodge.app.model.PaymentMode;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
    @Query("select coalesce(sum(p.amount), 0) from Payment p where p.createdAt between :start and :end")
    BigDecimal totalBetween(LocalDateTime start, LocalDateTime end);

    @Query("select coalesce(sum(p.amount), 0) from Payment p where p.mode = :mode and p.createdAt between :start and :end")
    BigDecimal totalByMode(PaymentMode mode, LocalDateTime start, LocalDateTime end);

    @Query("select coalesce(sum(p.amount), 0) from Payment p where p.createdAt between :start and :end")
    BigDecimal totalForMonth(LocalDateTime start, LocalDateTime end);
}
