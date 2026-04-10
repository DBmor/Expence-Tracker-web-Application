package com.expense.servlet;

import com.expense.dao.CategoryDAO;
import com.expense.model.Category;
import com.expense.util.DBConnection;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.*;
import java.util.List;

@WebServlet("/categories")
public class CategoryServlet extends HttpServlet {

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
            List<Category> categories = new CategoryDAO().getCategoriesByUser(userId);
            request.setAttribute("categories", categories);
            request.getRequestDispatcher("/pages/categories.jsp").forward(request, response);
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
                String catName = request.getParameter("categoryName");
                String catType = request.getParameter("categoryType");

                if (new CategoryDAO().checkCategoryExists(userId, catName, catType)) {
                    session.setAttribute("categoryError", "A " + catType + " category named '" + catName + "' already exists!");
                    response.sendRedirect(request.getContextPath() + "/categories");
                    return;
                }

                String sql = "INSERT INTO categories (user_id, category_name, category_type, icon, color) VALUES (?,?,?,?,?)";
                try (Connection con = DBConnection.getConnection();
                     PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setInt(1, userId);
                    ps.setString(2, catName);
                    ps.setString(3, catType);
                    ps.setString(4, request.getParameter("icon") != null ? request.getParameter("icon") : "label");
                    ps.setString(5, request.getParameter("color") != null ? request.getParameter("color") : "#2f8bd6");
                    ps.executeUpdate();
                }
            } else if ("delete".equals(action)) {
                String sql = "DELETE FROM categories WHERE id=? AND user_id=?";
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
        response.sendRedirect(request.getContextPath() + "/categories");
    }
}
