package com.expense.servlet;

import com.expense.dao.AccountDAO;
import com.expense.model.Account;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/accounts")
public class AccountServlet extends HttpServlet {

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
            AccountDAO dao = new AccountDAO();
            List<Account> accounts = dao.getAccountsByUser(userId);
            BigDecimal totalBalance    = dao.getTotalBalance(userId);
            BigDecimal creditCardTotal = dao.getCreditCardTotal(userId);

            request.setAttribute("accounts",         accounts);
            request.setAttribute("totalBalance",     totalBalance);
            request.setAttribute("creditCardTotal",  creditCardTotal);
            request.setAttribute("netBalance",       totalBalance.add(creditCardTotal));

            request.getRequestDispatcher("/pages/accounts.jsp").forward(request, response);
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
            AccountDAO dao = new AccountDAO();
            if ("add".equals(action)) {
                Account a = new Account();
                a.setUserId(userId);
                a.setAccountName(request.getParameter("accountName"));
                a.setAccountType(request.getParameter("accountType"));
                String balStr = request.getParameter("balance");
                a.setBalance(balStr != null && !balStr.isEmpty() ? new BigDecimal(balStr) : BigDecimal.ZERO);
                a.setCurrency(request.getParameter("currency") != null ? request.getParameter("currency") : "USD");
                dao.addAccount(a);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        response.sendRedirect(request.getContextPath() + "/accounts");
    }
}
