package com.mypad.dto;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DateExpenseResponse {
    private LocalDate date;
    private BigDecimal totalExpense;
    private List<ExpenseItem> expenses;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class ExpenseItem {
        private Long id;
        private String description;
        private BigDecimal amount;
    }
}
