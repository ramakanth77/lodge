package com.lodge.app.repo;

import com.lodge.app.model.Booking;
import com.lodge.app.model.BookingStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface BookingRepository extends JpaRepository<Booking, Long> {
    Optional<Booking> findFirstByRoomIdAndStatus(Long roomId, BookingStatus status);
    List<Booking> findByStatusOrderByCheckInAtDesc(BookingStatus status);

    @Query("select coalesce(sum(b.totalAmount), 0) from Booking b where b.status = 'CHECKED_OUT' and b.checkoutAt between :start and :end")
    BigDecimal checkedOutTotal(LocalDateTime start, LocalDateTime end);

    @Query("select coalesce(sum(b.balanceAmount), 0) from Booking b where b.balanceAmount > 0")
    BigDecimal pendingTotal();

    @Query("select b.room.number as room, coalesce(sum(b.totalAmount), 0) as revenue from Booking b where b.status = 'CHECKED_OUT' group by b.room.number order by b.room.number")
    List<RoomRevenueView> roomRevenue();
}
