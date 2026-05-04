package com.lodge.app.repo;

import com.lodge.app.model.CompanionGuest;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CompanionGuestRepository extends JpaRepository<CompanionGuest, Long> {
    List<CompanionGuest> findByBookingIdOrderByIdAsc(Long bookingId);
}
