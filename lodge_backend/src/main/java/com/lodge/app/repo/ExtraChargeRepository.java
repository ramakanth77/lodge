package com.lodge.app.repo;

import com.lodge.app.model.ExtraCharge;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.math.BigDecimal;

public interface ExtraChargeRepository extends JpaRepository<ExtraCharge, Long> {
    @Query("select coalesce(sum(e.amount), 0) from ExtraCharge e where e.booking.id = :bookingId")
    BigDecimal totalForBooking(Long bookingId);
}
