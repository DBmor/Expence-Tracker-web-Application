package com.expense.servlet;

import com.expense.util.DBConnection;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fullName = request.getParameter("fullName");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String gender = request.getParameter("gender");
        String dob = request.getParameter("dob");

        try {
            // Check if username or email already exists
            String checkSql = "SELECT id FROM users WHERE username=? OR email=?";
            try (Connection con = DBConnection.getConnection();
                 PreparedStatement checkPs = con.prepareStatement(checkSql)) {
                
                checkPs.setString(1, username);
                checkPs.setString(2, email);
                ResultSet rs = checkPs.executeQuery();
                
                if (rs.next()) {
                    request.setAttribute("error", "Username or Email already exists!");
                    request.setAttribute("showRegister", "true");
                    request.getRequestDispatcher("/login.jsp").forward(request, response);
                    return;
                }
            }

            // Insert new user
            String insertSql = "INSERT INTO users (username, email, password, full_name, gender, date_of_birth) VALUES (?, ?, ?, ?, ?, ?)";
            try (Connection con = DBConnection.getConnection();
                 PreparedStatement ps = con.prepareStatement(insertSql)) {
                
                ps.setString(1, username);
                ps.setString(2, email);
                ps.setString(3, password); // In a real app, hash this!
                ps.setString(4, fullName);
                ps.setString(5, gender);
                ps.setString(6, dob);
                
                int rows = ps.executeUpdate();
                
                if (rows > 0) {
                    // Simulated Email Notification
                    System.out.println("\n=======================================================");
                    System.out.println("📧 SIMULATED EMAIL NOTIFICATION DISPATCHED");
                    System.out.println("To: " + email);
                    System.out.println("Subject: Welcome to Fast Budget, " + fullName + "!");
                    System.out.println("Body: Thank you for registering. You are now ready to take \n      control of your finances effortlessly.");
                    System.out.println("=======================================================\n");

                    // Set success and forward to login (front pane)
                    request.setAttribute("success", "Registration successful! Please sign in.");
                    request.getRequestDispatcher("/login.jsp").forward(request, response);
                } else {
                    request.setAttribute("error", "Failed to register. Try again.");
                    request.setAttribute("showRegister", "true");
                    request.getRequestDispatcher("/login.jsp").forward(request, response);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Database connection error.");
            request.setAttribute("showRegister", "true");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}
