package com.expense.dao;

import com.expense.model.Transaction;
import com.expense.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TransactionDAO {

    // ── INSERT ────────────────────────────────────────────────────
    public boolean addTransaction(Transaction t) throws SQLException {
        String sql = "INSERT INTO transactions (user_id, account_id, category_id, " +
                     "transaction_type, amount, description, transaction_date) VALUES (?,?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, t.getUserId());
            ps.setInt(2, t.getAccountId());
            ps.setInt(3, t.getCategoryId());
            ps.setString(4, t.getTransactionType());
            ps.setBigDecimal(5, t.getAmount());
            ps.setString(6, t.getDescription());
            ps.setDate(7, t.getTransactionDate());
            int rows = ps.executeUpdate();

            // Update account balance
            updateAccountBalance(t.getAccountId(), t.getAmount(), t.getTransactionType());
            return rows > 0;
        }
    }

    public void updateAccountBalance(int accountId, BigDecimal amount, String type) throws SQLException {
        String sql = type.equals("income")
                ? "UPDATE accounts SET balance = balance + ? WHERE id = ?"
                : "UPDATE accounts SET balance = balance - ? WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBigDecimal(1, amount);
            ps.setInt(2, accountId);
            ps.executeUpdate();
        }
    }

    // ── SELECT ALL FOR USER (with JOIN) ───────────────────────────
    public List<Transaction> getTransactionsByUser(int userId) throws SQLException {
        List<Transaction> list = new ArrayList<>();
        String sql = "SELECT t.*, c.category_name, c.icon, c.color, a.account_name " +
                     "FROM transactions t " +
                     "JOIN categories c ON t.category_id = c.id " +
                     "JOIN accounts   a ON t.account_id  = a.id " +
                     "WHERE t.user_id = ? ORDER BY t.transaction_date DESC, t.id DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Transaction t = mapRow(rs);
                list.add(t);
            }
        }
        return list;
    }

    // ── SELECT THIS MONTH ─────────────────────────────────────────
    public List<Transaction> getThisMonthTransactions(int userId) throws SQLException {
        List<Transaction> list = new ArrayList<>();
        String sql = "SELECT t.*, c.category_name, c.icon, c.color, a.account_name " +
                     "FROM transactions t " +
                     "JOIN categories c ON t.category_id = c.id " +
                     "JOIN accounts   a ON t.account_id  = a.id " +
                     "WHERE t.user_id = ? " +
                     "  AND MONTH(t.transaction_date) = MONTH(CURDATE()) " +
                     "  AND YEAR(t.transaction_date)  = YEAR(CURDATE()) " +
                     "ORDER BY t.transaction_date DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    // ── MONTHLY INCOME / EXPENSE TOTALS ───────────────────────────
    public BigDecimal getMonthlyTotal(int userId, String type, int month, int year) throws SQLException {
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM transactions " +
                     "WHERE user_id=? AND transaction_type=? " +
                     "  AND MONTH(transaction_date)=? AND YEAR(transaction_date)=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, type);
            ps.setInt(3, month);
            ps.setInt(4, year);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getBigDecimal(1);
        }
        return BigDecimal.ZERO;
    }

    // ── DELETE ────────────────────────────────────────────────────
    public boolean deleteTransaction(int id) throws SQLException {
        String sql = "DELETE FROM transactions WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    // ── READ SINGLE BY ID ─────────────────────────────────────────
    public Transaction getTransactionById(int id) throws SQLException {
        String sql = "SELECT * FROM transactions WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Transaction t = new Transaction();
                t.setId(rs.getInt("id"));
                t.setUserId(rs.getInt("user_id"));
                t.setAccountId(rs.getInt("account_id"));
                t.setCategoryId(rs.getInt("category_id"));
                t.setTransactionType(rs.getString("transaction_type"));
                t.setAmount(rs.getBigDecimal("amount"));
                t.setDescription(rs.getString("description"));
                t.setTransactionDate(rs.getDate("transaction_date"));
                return t;
            }
        }
        return null;
    }

    // ── UPDATE ────────────────────────────────────────────────────
    public boolean updateTransaction(Transaction t) throws SQLException {
        String sql = "UPDATE transactions SET account_id=?, category_id=?, transaction_type=?, amount=?, description=?, transaction_date=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, t.getAccountId());
            ps.setInt(2, t.getCategoryId());
            ps.setString(3, t.getTransactionType());
            ps.setBigDecimal(4, t.getAmount());
            ps.setString(5, t.getDescription());
            ps.setDate(6, t.getTransactionDate());
            ps.setInt(7, t.getId());
            return ps.executeUpdate() > 0;
        }
    }

    // ── MAP ROW ───────────────────────────────────────────────────
    private Transaction mapRow(ResultSet rs) throws SQLException {
        Transaction t = new Transaction();
        t.setId(rs.getInt("id"));
        t.setUserId(rs.getInt("user_id"));
        t.setAccountId(rs.getInt("account_id"));
        t.setCategoryId(rs.getInt("category_id"));
        t.setTransactionType(rs.getString("transaction_type"));
        t.setAmount(rs.getBigDecimal("amount"));
        t.setDescription(rs.getString("description"));
        t.setTransactionDate(rs.getDate("transaction_date"));
        t.setCategoryName(rs.getString("category_name"));
        t.setAccountName(rs.getString("account_name"));
        t.setIcon(rs.getString("icon"));
        t.setColor(rs.getString("color"));
        return t;
    }

    // ── DAILY CHART AGGREGATES ────────────────────────────────────
    public List<Object[]> getDailyAggregates(int userId, int days) throws SQLException {
        List<Object[]> results = new ArrayList<>();
        String sql = "SELECT transaction_date, transaction_type, SUM(amount) as daily_total " +
                     "FROM transactions " +
                     "WHERE user_id = ? AND transaction_date >= DATE_SUB(CURDATE(), INTERVAL ? DAY) " +
                     "GROUP BY transaction_date, transaction_type " +
                     "ORDER BY transaction_date ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, days - 1); // 7 days means today + 6 prev days
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                results.add(new Object[]{
                    rs.getDate("transaction_date").toLocalDate(),
                    rs.getString("transaction_type"),
                    rs.getBigDecimal("daily_total")
                });
            }
        }
        return results;
    }
}
