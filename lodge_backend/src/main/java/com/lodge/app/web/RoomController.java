package com.lodge.app.web;

import com.lodge.app.model.Room;
import com.lodge.app.model.RoomStatus;
import com.lodge.app.repo.RoomRepository;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/rooms")
@CrossOrigin
public class RoomController {
    private final RoomRepository rooms;

    public RoomController(RoomRepository rooms) {
        this.rooms = rooms;
    }

    @GetMapping
    public List<Room> all() {
        return rooms.findAll();
    }

    @PostMapping
    public Room create(@RequestBody RoomRequest request) {
        Room room = new Room(request.number, request.type, request.dailyRent);
        room.setStatus(RoomStatus.AVAILABLE);
        return rooms.save(room);
    }

    @PostMapping("/{id}/status")
    public Room status(@PathVariable Long id, @RequestBody RoomStatusRequest request) {
        Room room = rooms.findById(id).orElseThrow();
        room.setStatus(RoomStatus.valueOf(request.status.toUpperCase()));
        return rooms.save(room);
    }
}
