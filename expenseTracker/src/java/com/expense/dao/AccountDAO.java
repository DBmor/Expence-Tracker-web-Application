package com.expense.dao;

import com.expense.model.Account;
import com.expense.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AccountDAO {

    public List<Account> getAccountsByUser(int userId) throws SQLException {
        List<Account> list = new ArrayList<>();
        String sql = "SELECT * FROM accounts WHERE user_id = ? ORDER BY account_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Account a = new Account();
                a.setId(rs.getInt("id"));
                a.setUserId(rs.getInt("user_id"));
                a.setAccountName(rs.getString("account_name"));
                a.setAccountType(rs.getString("account_type"));
                a.setBalance(rs.getBigDecimal("balance"));
                a.setCurrency(rs.getString("currency"));
                list.add(a);
            }
        }
        return list;
    }

    public BigDecimal getTotalBalance(int userId) throws SQLException {
        String sql = "SELECT COALESCE(SUM(balance), 0) FROM accounts " +
                     "WHERE user_id = ? AND account_type != 'credit_card'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getBigDecimal(1);
        }
        return BigDecimal.ZERO;
    }

    public BigDecimal getCreditCardTotal(int userId) throws SQLException {
        String sql = "SELECT COALESCE(SUM(balance), 0) FROM accounts " +
                     "WHERE user_id = ? AND account_type = 'credit_card'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getBigDecimal(1);
        }
        return BigDecimal.ZERO;
    }

    public boolean addAccount(Account a) throws SQLException {
        String sql = "INSERT INTO accounts (user_id, account_name, account_type, balance, currency) VALUES (?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, a.getUserId());
            ps.setString(2, a.getAccountName());
            ps.setString(3, a.getAccountType());
            ps.setBigDecimal(4, a.getBalance());
            ps.setString(5, a.getCurrency());
            return ps.executeUpdate() > 0;
        }
    }
}
