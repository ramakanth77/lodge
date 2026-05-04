package com.lodge.app.repo;

import com.lodge.app.model.Expense;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public interface ExpenseRepository extends JpaRepository<Expense, Long> {
    List<Expense> findByCreatedAtBetweenOrderByCreatedAtDesc(LocalDateTime start, LocalDateTime end);
    @Query("select coalesce(sum(e.amount), 0) from Expense e where e.createdAt between :start and :end")
    BigDecimal totalBetween(LocalDateTime start, LocalDateTime end);
}
