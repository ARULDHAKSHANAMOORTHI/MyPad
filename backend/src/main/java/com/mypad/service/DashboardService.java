package com.mypad.service;

import com.mypad.dto.DashboardResponse;
import com.mypad.model.Wallet;
import com.mypad.repository.ExpenseRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;

@Service
@RequiredArgsConstructor
public class DashboardService {

    private final ExpenseRepository expenseRepository;
    private final WalletService walletService;

    public DashboardResponse getDashboard() {
        LocalDate today = LocalDate.now();
        LocalDate weekStart = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        LocalDate monthStart = today.withDayOfMonth(1);

        BigDecimal todayExpense = expenseRepository.sumByDate(today);
        BigDecimal weeklyExpense = expenseRepository.sumBetweenDates(weekStart, today);
        BigDecimal monthlyExpense = expenseRepository.sumBetweenDates(monthStart, today);

        Wallet wallet = walletService.getOrCreateWallet();
        boolean balanceAvailable = wallet.getInitialAmount() != null;

        DashboardResponse.DashboardResponseBuilder builder = DashboardResponse.builder()
                .todayExpense(todayExpense)
                .weeklyExpense(weeklyExpense)
                .monthlyExpense(monthlyExpense)
                .balanceAvailable(balanceAvailable);

        if (balanceAvailable) {
            BigDecimal totalExpenses = expenseRepository.sumAll();
            builder.balance(wallet.getInitialAmount().subtract(totalExpenses));
        }

        return builder.build();
    }
}
