package com.expense.servlet;

import com.expense.dao.*;
import com.expense.model.*;
import com.expense.util.DBConnection;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int userId = (int) session.getAttribute("userId");

        try {
            AccountDAO     accountDAO     = new AccountDAO();
            TransactionDAO transactionDAO = new TransactionDAO();
            BudgetDAO      budgetDAO      = new BudgetDAO();

            // ── Accounts & balances ───────────────────────────────
            List<Account> accounts    = accountDAO.getAccountsByUser(userId);
            BigDecimal totalBalance   = accountDAO.getTotalBalance(userId);
            BigDecimal creditCardTotal = accountDAO.getCreditCardTotal(userId);
            BigDecimal netBalance     = totalBalance.add(creditCardTotal);

            // ── This month ────────────────────────────────────────
            Calendar cal = Calendar.getInstance();
            int thisMonth = cal.get(Calendar.MONTH) + 1;
            int thisYear  = cal.get(Calendar.YEAR);
            BigDecimal thisMonthIncome  = transactionDAO.getMonthlyTotal(userId, "income",  thisMonth, thisYear);
            BigDecimal thisMonthExpense = transactionDAO.getMonthlyTotal(userId, "expense", thisMonth, thisYear);

            // ── Last month ────────────────────────────────────────
            cal.add(Calendar.MONTH, -1);
            int lastMonth = cal.get(Calendar.MONTH) + 1;
            int lastYear  = cal.get(Calendar.YEAR);
            BigDecimal lastMonthIncome  = transactionDAO.getMonthlyTotal(userId, "income",  lastMonth, lastYear);
            BigDecimal lastMonthExpense = transactionDAO.getMonthlyTotal(userId, "expense", lastMonth, lastYear);

            // ── Recent transactions & Budgets ─────────────────────
            List<Transaction> transactions = transactionDAO.getTransactionsByUser(userId);
            List<Budget> budgets = budgetDAO.getBudgetsByUser(userId);

            // ── Generate Dynamic Charting Data for 7 Days ─────────
            int daysToTrack = 7;
            List<Object[]> dailyAggregates = transactionDAO.getDailyAggregates(userId, daysToTrack);
            
            // Generate full map of the last 7 days zero-filled
            LocalDate today = LocalDate.now();
            List<String> chartLabels = new ArrayList<>();
            List<BigDecimal> charExpense = new ArrayList<>();
            List<BigDecimal> charIncome = new ArrayList<>();
            List<BigDecimal> runningBalance = new ArrayList<>();
            
            // Maps for fast aggregation by date
            Map<LocalDate, BigDecimal> dailyInc = new HashMap<>();
            Map<LocalDate, BigDecimal> dailyExp = new HashMap<>();
            for (Object[] row : dailyAggregates) {
                LocalDate d = (LocalDate) row[0];
                String type = (String) row[1];
                BigDecimal amt = (BigDecimal) row[2];
                if ("income".equals(type)) dailyInc.put(d, amt);
                else dailyExp.put(d, amt);
            }

            // To calculate "Balance Over Time", we walk backward from today's known netBalance
            // For example: Today's Start Balance = netBalance - (today's net income).
            // But since chart shows end-of-day balances, balance at end of 'today' IS netBalance.
            // Balance yesterday = today's balance - today's net change.
            BigDecimal currentRunningBalance = netBalance;
            LinkedList<BigDecimal> backwardsBalances = new LinkedList<>();
            
            DateTimeFormatter dtf = DateTimeFormatter.ofPattern("MMM d");
            
            for (int i = 0; i < daysToTrack; i++) {
                LocalDate d = today.minusDays(daysToTrack - 1 - i); // Chronological: from 6 days ago -> today
                
                BigDecimal inc = dailyInc.getOrDefault(d, BigDecimal.ZERO);
                BigDecimal exp = dailyExp.getOrDefault(d, BigDecimal.ZERO);
                
                chartLabels.add("'" + d.format(dtf) + "'");
                charExpense.add(exp);
                charIncome.add(inc);
            }

            // Calculate historical running balances (backward)
            for (int i = daysToTrack - 1; i >= 0; i--) {
                backwardsBalances.addFirst(currentRunningBalance);
                LocalDate d = today.minusDays(daysToTrack - 1 - i);
                BigDecimal netChangeForDay = charIncome.get(i).subtract(charExpense.get(i));
                currentRunningBalance = currentRunningBalance.subtract(netChangeForDay);
            }
            runningBalance.addAll(backwardsBalances);

            // Convert to JS-ready strings
            request.setAttribute("chartLabels", chartLabels.toString());
            request.setAttribute("chartExpense", charExpense.toString());
            request.setAttribute("chartIncome", charIncome.toString());
            request.setAttribute("chartBalance", runningBalance.toString());

            // ── Set attributes ────────────────────────────────────
            request.setAttribute("accounts",         accounts);
            request.setAttribute("totalBalance",     totalBalance);
            request.setAttribute("creditCardTotal",  creditCardTotal);
            request.setAttribute("netBalance",       netBalance);
            request.setAttribute("thisMonthIncome",  thisMonthIncome);
            request.setAttribute("thisMonthExpense", thisMonthExpense);
            request.setAttribute("lastMonthIncome",  lastMonthIncome);
            request.setAttribute("lastMonthExpense", lastMonthExpense);
            request.setAttribute("transactions",     transactions);
            request.setAttribute("budgets",          budgets);

            request.getRequestDispatcher("/pages/dashboard.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Database error: " + e.getMessage());
            request.getRequestDispatcher("/pages/error.jsp").forward(request, response);
        }
    }
}
