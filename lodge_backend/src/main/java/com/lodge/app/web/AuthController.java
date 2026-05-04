package com.lodge.app.web;

import com.lodge.app.repo.StaffUserRepository;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin
public class AuthController {
    private final StaffUserRepository users;
    public AuthController(StaffUserRepository users) { this.users = users; }

    @PostMapping("/login")
    public Map<String, Object> login(@RequestBody LoginRequest request) {
        var user = users.findByUsernameAndActiveTrue(request.username)
            .filter(u -> u.getPassword().equals(request.password))
            .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid login"));
        return Map.of("username", user.getUsername(), "role", user.getRole());
    }
}
