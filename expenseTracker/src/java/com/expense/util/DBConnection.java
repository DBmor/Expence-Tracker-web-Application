package com.expense.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Database Connection Utility
 * NetBeans 8.2 + MySQL
 */
public class DBConnection {

    // ── CHANGE THESE TO MATCH YOUR MYSQL SETUP ──────────────────
    private static final String URL      = "jdbc:mysql://localhost:3306/expense_tracker1";
    private static final String USER     = "root";
    private static final String PASSWORD = "";          // your MySQL root password
    private static final String DRIVER   = "com.mysql.jdbc.Driver";
    // ────────────────────────────────────────────────────────────

    private static Connection connection = null;

    public static Connection getConnection() throws SQLException {
        try {
            if (connection == null || connection.isClosed()) {
                Class.forName(DRIVER);
                connection = DriverManager.getConnection(URL, USER, PASSWORD);
            }
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver not found. Add mysql-connector-java.jar to Libraries.", e);
        }
        return connection;
    }

    public static void closeConnection() {
        try {
            if (connection != null && !connection.isClosed()) {
                connection.close();
                connection = null;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
