package com.lodge.app.repo;

import com.lodge.app.model.Reservation;
import com.lodge.app.model.ReservationStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ReservationRepository extends JpaRepository<Reservation, Long> {
    List<Reservation> findByStatusOrderByReservedFromAsc(ReservationStatus status);
    Optional<Reservation> findFirstByRoomIdAndStatusOrderByReservedFromAsc(Long roomId, ReservationStatus status);
}
