package com.lodge.app.web;

import com.lodge.app.model.Expense;
import com.lodge.app.repo.ExpenseRepository;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/expenses")
@CrossOrigin
public class ExpenseController {
    private final ExpenseRepository expenses;
    public ExpenseController(ExpenseRepository expenses) { this.expenses = expenses; }

    @GetMapping("/today")
    public List<Expense> today() {
        var start = LocalDate.now().atStartOfDay();
        var end = LocalDate.now().plusDays(1).atStartOfDay().minusNanos(1);
        return expenses.findByCreatedAtBetweenOrderByCreatedAtDesc(start, end);
    }

    @PostMapping
    public Expense create(@RequestBody ExpenseRequest request) {
        Expense expense = new Expense();
        expense.setCategory(request.category == null ? "General" : request.category);
        expense.setDescription(request.description == null ? "Expense" : request.description);
        expense.setAmount(request.amount);
        return expenses.save(expense);
    }
}
