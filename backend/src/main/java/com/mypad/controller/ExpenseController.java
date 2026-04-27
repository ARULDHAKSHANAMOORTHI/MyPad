package com.mypad.controller;

import com.mypad.dto.DateExpenseResponse;
import com.mypad.dto.ExpenseRequest;
import com.mypad.model.Expense;
import com.mypad.service.ExpenseService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/expenses")
@RequiredArgsConstructor
public class ExpenseController {

    private final ExpenseService expenseService;

    @PostMapping
    public ResponseEntity<Expense> create(@RequestBody ExpenseRequest request) {
        return ResponseEntity.ok(expenseService.create(request));
    }

    @GetMapping("/date")
    public ResponseEntity<DateExpenseResponse> getByDate(
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return ResponseEntity.ok(expenseService.getByDate(date));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Expense> update(@PathVariable Long id, @RequestBody ExpenseRequest request) {
        return ResponseEntity.ok(expenseService.update(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        expenseService.delete(id);
        return ResponseEntity.ok().build();
    }

    @GetMapping("/dates")
    public ResponseEntity<List<LocalDate>> getExpenseDates(
            @RequestParam int year, @RequestParam int month) {
        return ResponseEntity.ok(expenseService.getExpenseDatesInMonth(year, month));
    }
}
