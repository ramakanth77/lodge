package com.lodge.app.repo;

import com.lodge.app.model.StaffUser;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface StaffUserRepository extends JpaRepository<StaffUser, Long> {
    Optional<StaffUser> findByUsernameAndActiveTrue(String username);
}
