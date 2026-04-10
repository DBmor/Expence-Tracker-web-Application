package com.expense.servlet;

import com.expense.dao.BudgetDAO;
import com.expense.dao.CategoryDAO;
import com.expense.model.Budget;
import com.expense.model.Category;
import com.expense.util.DBConnection;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;
import java.util.List;

@WebServlet("/budgets")
public class BudgetServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        int userId = (int) session.getAttribute("userId");
        try {
            List<Budget>   budgets    = new BudgetDAO().getBudgetsByUser(userId);
            List<Category> categories = new CategoryDAO().getCategoriesByType(userId, "expense");
            request.setAttribute("budgets",    budgets);
            request.setAttribute("categories", categories);
            request.getRequestDispatcher("/pages/budgets.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("/pages/error.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        int userId = (int) session.getAttribute("userId");
        String action = request.getParameter("action");

        try {
            if ("add".equals(action)) {
                // budgetMonth format is "yyyy-MM" (e.g. "2026-04")
                String budgetMonth = request.getParameter("budgetMonth");
                String[] parts = budgetMonth.split("-");
                int year = Integer.parseInt(parts[0]);
                int month = Integer.parseInt(parts[1]);
                
                // Construct Date bounds
                java.time.YearMonth ym = java.time.YearMonth.of(year, month);
                java.sql.Date startDate = java.sql.Date.valueOf(ym.atDay(1));
                java.sql.Date endDate   = java.sql.Date.valueOf(ym.atEndOfMonth());
                int categoryId = Integer.parseInt(request.getParameter("categoryId"));

                // Constraint Check: 1 Budget per Category per Month
                String checkSql = "SELECT COUNT(*) FROM budgets WHERE user_id=? AND category_id=? AND start_date=? AND end_date=?";
                try (Connection con = DBConnection.getConnection();
                     PreparedStatement checkPs = con.prepareStatement(checkSql)) {
                    checkPs.setInt(1, userId);
                    checkPs.setInt(2, categoryId);
                    checkPs.setDate(3, startDate);
                    checkPs.setDate(4, endDate);
                    ResultSet rs = checkPs.executeQuery();
                    if (rs.next() && rs.getInt(1) > 0) {
                        // Forward error explicitly so user sees why it failed
                        request.setAttribute("error", "You already have a budget for this category in " + budgetMonth + ".");
                        doGet(request, response);
                        return;
                    }
                }

                // Passed constraint! Allow Insert.
                String sql = "INSERT INTO budgets (user_id, category_id, budget_limit, spent_amount, start_date, end_date) VALUES (?,?,?,0,?,?)";
                try (Connection con = DBConnection.getConnection();
                     PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, userId);
                    ps.setInt(2, categoryId);
                    ps.setBigDecimal(3, new BigDecimal(request.getParameter("budgetLimit")));
                    ps.setDate(4, startDate);
                    ps.setDate(5, endDate);
                    ps.executeUpdate();
                }
            } else if ("delete".equals(action)) {
                String sql = "DELETE FROM budgets WHERE id=? AND user_id=?";
                try (Connection con = DBConnection.getConnection();
                     PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, Integer.parseInt(request.getParameter("id")));
                    ps.setInt(2, userId);
                    ps.executeUpdate();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect(request.getContextPath() + "/budgets");
    }
}
