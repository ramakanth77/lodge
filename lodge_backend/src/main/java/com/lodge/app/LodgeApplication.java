package com.lodge.app;

import com.lodge.app.model.Room;
import com.lodge.app.model.RoomStatus;
import com.lodge.app.model.StaffUser;
import com.lodge.app.repo.RoomRepository;
import com.lodge.app.repo.StaffUserRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;

import java.math.BigDecimal;
import java.util.List;

@SpringBootApplication
public class LodgeApplication {
    public static void main(String[] args) {
        SpringApplication.run(LodgeApplication.class, args);
    }

    @Bean
    CommandLineRunner seed(RoomRepository rooms, StaffUserRepository users, @Value("${app.seed:true}") boolean seed) {
        return args -> {
            if (users.count() == 0) {
                StaffUser admin = new StaffUser();
                admin.setUsername("admin");
                admin.setPassword("admin");
                admin.setRole("OWNER");
                users.save(admin);
            }
            if (!seed || rooms.count() > 0) return;
            List.of(
                new Room("101", "Single", new BigDecimal("1200")),
                new Room("102", "Double", new BigDecimal("1800")),
                new Room("103", "Double", new BigDecimal("1800")),
                new Room("104", "Deluxe", new BigDecimal("2500")),
                new Room("105", "Family", new BigDecimal("3200"))
            ).forEach(room -> {
                room.setStatus(RoomStatus.AVAILABLE);
                rooms.save(room);
            });
        };
    }
}
