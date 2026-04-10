package com.expense.dao;

import com.expense.model.Budget;
import com.expense.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BudgetDAO {

    public List<Budget> getBudgetsByUser(int userId) throws SQLException {
        List<Budget> list = new ArrayList<>();
        String sql = "SELECT b.*, c.category_name, c.icon, c.color " +
                     "FROM budgets b JOIN categories c ON b.category_id = c.id " +
                     "WHERE b.user_id = ? ORDER BY b.start_date DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Budget b = new Budget();
                b.setId(rs.getInt("id"));
                b.setUserId(rs.getInt("user_id"));
                b.setCategoryId(rs.getInt("category_id"));
                b.setBudgetLimit(rs.getBigDecimal("budget_limit"));
                b.setSpentAmount(rs.getBigDecimal("spent_amount"));
                b.setStartDate(rs.getDate("start_date"));
                b.setEndDate(rs.getDate("end_date"));
                b.setCategoryName(rs.getString("category_name"));
                b.setIcon(rs.getString("icon"));
                b.setColor(rs.getString("color"));
                list.add(b);
            }
        }
        return list;
    }

    // ── CHECK IF TRANSACTION BREAKS BUDGET ──────────────────────────
    public String checkBudgetExceeded(int userId, int categoryId, java.math.BigDecimal newAmount, Date txnDate) throws SQLException {
        return checkBudgetExceeded(userId, categoryId, newAmount, txnDate, java.math.BigDecimal.ZERO);
    }

    public String checkBudgetExceeded(int userId, int categoryId, java.math.BigDecimal newAmount, Date txnDate, java.math.BigDecimal excludeAmount) throws SQLException {
        String sql = "SELECT c.category_name, b.budget_limit, b.spent_amount " +
                     "FROM budgets b JOIN categories c ON b.category_id = c.id " +
                     "WHERE b.user_id = ? AND b.category_id = ? " +
                     "  AND ? BETWEEN b.start_date AND b.end_date";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, categoryId);
            ps.setDate(3, txnDate);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                String catName = rs.getString("category_name");
                java.math.BigDecimal limit = rs.getBigDecimal("budget_limit");
                java.math.BigDecimal spent = rs.getBigDecimal("spent_amount");
                
                java.math.BigDecimal projected = spent.subtract(excludeAmount).add(newAmount);
                if (projected.compareTo(limit) > 0) {
                    return "Cannot add expense! This exceeds your Budget Limit for '" + catName + "'. Limit: " + limit + ", Projected: " + projected;
                }
            }
        }
        return null; // OK
    }

    // ── UPDATE SPENT AMOUNT FOR ACTIVE BUDGET ───────────────────────
    public void addSpentAmount(int userId, int categoryId, java.math.BigDecimal amount, Date txnDate) throws SQLException {
        String sql = "UPDATE budgets SET spent_amount = spent_amount + ? " +
                     "WHERE user_id = ? AND category_id = ? " +
                     "  AND ? BETWEEN start_date AND end_date";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBigDecimal(1, amount);
            ps.setInt(2, userId);
            ps.setInt(3, categoryId);
            ps.setDate(4, txnDate);
            ps.executeUpdate();
        }
    }
}
