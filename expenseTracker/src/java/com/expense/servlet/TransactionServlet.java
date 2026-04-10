package com.expense.servlet;

import com.expense.dao.*;
import com.expense.model.*;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;
import java.util.List;

@WebServlet("/transaction")
public class TransactionServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        int userId = (int) session.getAttribute("userId");

        try {
            if ("add".equals(action)) {
                // ── Add new transaction ───────────────────────────
                Transaction t = new Transaction();
                t.setUserId(userId);
                t.setAccountId(Integer.parseInt(request.getParameter("accountId")));
                t.setCategoryId(Integer.parseInt(request.getParameter("categoryId")));
                t.setTransactionType(request.getParameter("transactionType"));
                t.setAmount(new BigDecimal(request.getParameter("amount")));
                t.setDescription(request.getParameter("description"));
                t.setTransactionDate(Date.valueOf(request.getParameter("transactionDate")));

                if ("expense".equals(t.getTransactionType())) {
                    BudgetDAO budgetDAO = new BudgetDAO();
                    String budgetError = budgetDAO.checkBudgetExceeded(userId, t.getCategoryId(), t.getAmount(), t.getTransactionDate());
                    if (budgetError != null) {
                        session.setAttribute("budgetError", budgetError);
                        response.sendRedirect(request.getContextPath() + "/dashboard");
                        return;
                    }
                    // OK to insert
                    if (new TransactionDAO().addTransaction(t)) {
                        budgetDAO.addSpentAmount(userId, t.getCategoryId(), t.getAmount(), t.getTransactionDate());
                    }
                } else {
                    new TransactionDAO().addTransaction(t);
                }

            } else if ("delete".equals(action)) {
                // ── Delete transaction ────────────────────────────
                int id = Integer.parseInt(request.getParameter("id"));
                TransactionDAO dao = new TransactionDAO();
                Transaction oldT = dao.getTransactionById(id);
                if (oldT != null && oldT.getUserId() == userId) {
                    // Reverse the account balance
                    dao.updateAccountBalance(oldT.getAccountId(), oldT.getAmount(), "income".equals(oldT.getTransactionType()) ? "expense" : "income");
                    
                    // Reverse budget spent_amount if expense
                    if ("expense".equals(oldT.getTransactionType())) {
                        new BudgetDAO().addSpentAmount(userId, oldT.getCategoryId(), oldT.getAmount().negate(), oldT.getTransactionDate());
                    }
                    dao.deleteTransaction(id);
                }

            } else if ("edit".equals(action)) {
                // ── Edit transaction ────────────────────────────
                int id = Integer.parseInt(request.getParameter("id"));
                TransactionDAO dao = new TransactionDAO();
                Transaction oldT = dao.getTransactionById(id);
                if (oldT != null && oldT.getUserId() == userId) {
                    Transaction newT = new Transaction();
                    newT.setId(id);
                    newT.setUserId(userId);
                    newT.setAccountId(Integer.parseInt(request.getParameter("accountId")));
                    newT.setCategoryId(Integer.parseInt(request.getParameter("categoryId")));
                    newT.setTransactionType(request.getParameter("transactionType"));
                    newT.setAmount(new BigDecimal(request.getParameter("amount")));
                    newT.setDescription(request.getParameter("description"));
                    newT.setTransactionDate(Date.valueOf(request.getParameter("transactionDate")));

                    BudgetDAO budgetDAO = new BudgetDAO();
                    
                    // 1. Budget Verification if new is expense
                    if ("expense".equals(newT.getTransactionType())) {
                        BigDecimal excludeAmt = ("expense".equals(oldT.getTransactionType()) && oldT.getCategoryId() == newT.getCategoryId()) ? oldT.getAmount() : BigDecimal.ZERO;
                        String budgetError = budgetDAO.checkBudgetExceeded(userId, newT.getCategoryId(), newT.getAmount(), newT.getTransactionDate(), excludeAmt);
                        
                        if (budgetError != null) {
                            session.setAttribute("budgetError", budgetError);
                            // Bounce back to same referring page
                            String referer = request.getHeader("referer");
                            response.sendRedirect(referer != null ? referer : request.getContextPath() + "/dashboard");
                            return;
                        }
                    }

                    // 2. Reverse Old Transaction Attributes
                    dao.updateAccountBalance(oldT.getAccountId(), oldT.getAmount(), "income".equals(oldT.getTransactionType()) ? "expense" : "income");
                    if ("expense".equals(oldT.getTransactionType())) {
                        budgetDAO.addSpentAmount(userId, oldT.getCategoryId(), oldT.getAmount().negate(), oldT.getTransactionDate());
                    }

                    // 3. Update Transaction Record
                    dao.updateTransaction(newT);

                    // 4. Apply New Transaction Attributes
                    dao.updateAccountBalance(newT.getAccountId(), newT.getAmount(), newT.getTransactionType());
                    if ("expense".equals(newT.getTransactionType())) {
                        budgetDAO.addSpentAmount(userId, newT.getCategoryId(), newT.getAmount(), newT.getTransactionDate());
                    }
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("flashError", "Transaction error: " + e.getMessage());
        }

        response.sendRedirect(request.getContextPath() + "/dashboard");
    }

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
            CategoryDAO categoryDAO = new CategoryDAO();
            AccountDAO  accountDAO  = new AccountDAO();

            List<Category> incomeCategories  = categoryDAO.getCategoriesByType(userId, "income");
            List<Category> expenseCategories = categoryDAO.getCategoriesByType(userId, "expense");
            List<Account>  accounts          = accountDAO.getAccountsByUser(userId);

            request.setAttribute("incomeCategories",  incomeCategories);
            request.setAttribute("expenseCategories", expenseCategories);
            request.setAttribute("accounts",          accounts);

            request.getRequestDispatcher("/pages/transactions.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }
}
