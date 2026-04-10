package com.expense.dao;

import com.expense.model.Category;
import com.expense.model.Budget;
import com.expense.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CategoryDAO {

    public List<Category> getCategoriesByUser(int userId) throws SQLException {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM categories WHERE user_id = ? ORDER BY category_type, category_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Category c = new Category();
                c.setId(rs.getInt("id"));
                c.setUserId(rs.getInt("user_id"));
                c.setCategoryName(rs.getString("category_name"));
                c.setCategoryType(rs.getString("category_type"));
                c.setIcon(rs.getString("icon"));
                c.setColor(rs.getString("color"));
                list.add(c);
            }
        }
        return list;
    }

    public List<Category> getCategoriesByType(int userId, String type) throws SQLException {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM categories WHERE user_id = ? AND category_type = ? ORDER BY category_name";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, type);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Category c = new Category();
                c.setId(rs.getInt("id"));
                c.setCategoryName(rs.getString("category_name"));
                c.setCategoryType(rs.getString("category_type"));
                c.setIcon(rs.getString("icon"));
                c.setColor(rs.getString("color"));
                list.add(c);
            }
        }
        return list;
    }

    public boolean checkCategoryExists(int userId, String categoryName, String categoryType) throws SQLException {
        String sql = "SELECT COUNT(*) FROM categories WHERE user_id = ? AND category_type = ? AND LOWER(category_name) = LOWER(?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setString(2, categoryType);
            ps.setString(3, categoryName);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        }
        return false;
    }
}
