package com.lodge.app.repo;

import com.lodge.app.model.Room;
import com.lodge.app.model.RoomStatus;
import org.springframework.data.jpa.repository.JpaRepository;

public interface RoomRepository extends JpaRepository<Room, Long> {
    long countByStatus(RoomStatus status);
}
