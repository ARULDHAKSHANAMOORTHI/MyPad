package com.mypad.service;

import com.mypad.dto.DateExpenseResponse;
import com.mypad.dto.ExpenseRequest;
import com.mypad.model.Expense;
import com.mypad.repository.ExpenseRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ExpenseService {

    private final ExpenseRepository expenseRepository;

    public Expense create(ExpenseRequest request) {
        Expense expense = Expense.builder()
                .description(request.getDescription())
                .amount(request.getAmount())
                .date(request.getDate() != null ? request.getDate() : LocalDate.now())
                .build();
        return expenseRepository.save(expense);
    }

    public DateExpenseResponse getByDate(LocalDate date) {
        List<Expense> expenses = expenseRepository.findByDateOrderByIdDesc(date);
        List<DateExpenseResponse.ExpenseItem> items = expenses.stream()
                .map(e -> DateExpenseResponse.ExpenseItem.builder()
                        .id(e.getId())
                        .description(e.getDescription())
                        .amount(e.getAmount())
                        .build())
                .toList();

        return DateExpenseResponse.builder()
                .date(date)
                .totalExpense(expenseRepository.sumByDate(date))
                .expenses(items)
                .build();
    }

    public Expense update(Long id, ExpenseRequest request) {
        Expense expense = expenseRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Expense not found"));
        expense.setDescription(request.getDescription());
        expense.setAmount(request.getAmount());
        if (request.getDate() != null) {
            expense.setDate(request.getDate());
        }
        return expenseRepository.save(expense);
    }

    public void delete(Long id) {
        expenseRepository.deleteById(id);
    }

    public List<LocalDate> getExpenseDatesInMonth(int year, int month) {
        LocalDate start = LocalDate.of(year, month, 1);
        LocalDate end = start.withDayOfMonth(start.lengthOfMonth());
        return expenseRepository.findDistinctDatesBetween(start, end);
    }
}
