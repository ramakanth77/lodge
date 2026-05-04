package com.lodge.app.web;

import com.lodge.app.model.HotelSettings;
import com.lodge.app.repo.HotelSettingsRepository;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;

@RestController
@RequestMapping("/api/settings")
@CrossOrigin
public class SettingsController {
    private final HotelSettingsRepository settings;

    public SettingsController(HotelSettingsRepository settings) {
        this.settings = settings;
    }

    @GetMapping
    public HotelSettings get() {
        return settings.findById(1L).orElseGet(() -> settings.save(new HotelSettings()));
    }

    @PutMapping
    public HotelSettings save(@RequestBody SettingsRequest request) {
        HotelSettings current = settings.findById(1L).orElseGet(HotelSettings::new);
        current.setId(1L);
        current.setLodgeName(request.lodgeName);
        current.setOurGstNumber(request.ourGstNumber);
        current.setSgstPercent(request.sgstPercent == null ? BigDecimal.ZERO : request.sgstPercent);
        current.setCgstPercent(request.cgstPercent == null ? BigDecimal.ZERO : request.cgstPercent);
        current.setAddress(request.address);
        current.setPhone(request.phone);
        current.setEmail(request.email);
        return settings.save(current);
    }
}
