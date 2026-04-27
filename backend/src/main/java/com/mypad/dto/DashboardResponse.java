package com.mypad.dto;

import lombok.*;
import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DashboardResponse {
    private BigDecimal todayExpense;
    private BigDecimal weeklyExpense;
    private BigDecimal monthlyExpense;
    private boolean balanceAvailable;
    private BigDecimal balance;
}
