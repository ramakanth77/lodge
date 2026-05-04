package com.lodge.app.repo;

import com.lodge.app.model.KotOrder;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface KotOrderRepository extends JpaRepository<KotOrder, Long> {
    List<KotOrder> findByBookingIdOrderByCreatedAtDesc(Long bookingId);
}
