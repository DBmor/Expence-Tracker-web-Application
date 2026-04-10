<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.math.BigDecimal, java.text.NumberFormat, java.util.Locale" %>
<%@ page import="com.expense.model.Account" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    List<Account> accounts     = (List<Account>) request.getAttribute("accounts");
    BigDecimal totalBalance    = (BigDecimal) request.getAttribute("totalBalance");
    BigDecimal creditCardTotal = (BigDecimal) request.getAttribute("creditCardTotal");
    BigDecimal netBalance      = (BigDecimal) request.getAttribute("netBalance");
    NumberFormat nf = NumberFormat.getNumberInstance(Locale.US);
    nf.setMinimumFractionDigits(2);
    nf.setMaximumFractionDigits(2);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Fast Budget — Accounts</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/dashboard.css">
</head>
<body>

<aside class="sidebar">
    <div class="sidebar-header">
        <div class="app-icon"><span class="material-icons">account_balance_wallet</span></div>
        <span class="app-name">Fast Budget</span>
    </div>
    <nav class="sidebar-nav">
        <a href="<%= request.getContextPath() %>/dashboard"   class="nav-item"><span class="material-icons">dashboard</span><span>Overview</span></a>
        <a href="<%= request.getContextPath() %>/transaction" class="nav-item"><span class="material-icons">swap_horiz</span><span>Transactions</span></a>
        <a href="<%= request.getContextPath() %>/accounts"    class="nav-item active"><span class="material-icons">account_balance</span><span>Accounts</span></a>
        <a href="<%= request.getContextPath() %>/budgets"     class="nav-item"><span class="material-icons">pie_chart</span><span>Budgets</span></a>
        <a href="<%= request.getContextPath() %>/categories"  class="nav-item"><span class="material-icons">category</span><span>Categories</span></a>
        <a href="<%= request.getContextPath() %>/logout"      class="nav-item" style="margin-top:auto;color:#f44336"><span class="material-icons">logout</span><span>Logout</span></a>
    </nav>
</aside>

<header class="topbar">
    <div class="topbar-left">
        <span class="material-icons topbar-menu">menu</span>
        <span class="topbar-title">Accounts</span>
    </div>
    <div class="topbar-right">
        <span class="user-name"><%= session.getAttribute("fullName") %></span>
    </div>
</header>

<main class="main-content">
    <div class="page-title">My Accounts</div>

    <!-- Summary Strip -->
    <div class="summary-strip">
        <div class="card" style="display:flex;align-items:center;gap:16px;">
            <div class="strip-icon blue"><span class="material-icons">account_balance_wallet</span></div>
            <div class="strip-body">
                <label>Total Balance</label>
                <div class="val positive"><%= nf.format(totalBalance) %></div>
            </div>
        </div>
        <div class="card" style="display:flex;align-items:center;gap:16px;">
            <div class="strip-icon red"><span class="material-icons">credit_card</span></div>
            <div class="strip-body">
                <label>Credit Cards</label>
                <div class="val negative"><%= nf.format(creditCardTotal) %></div>
            </div>
        </div>
        <div class="card" style="display:flex;align-items:center;gap:16px;">
            <div class="strip-icon green"><span class="material-icons">savings</span></div>
            <div class="strip-body">
                <label>Net Balance</label>
                <div class="val positive"><%= nf.format(netBalance) %></div>
            </div>
        </div>
    </div>

    <!-- Account Cards -->
    <div class="accounts-grid">
        <% if (accounts != null) {
            for (Account acc : accounts) {
                String iconName = "wallet".equals(acc.getAccountType()) ? "account_balance_wallet"
                                : "credit_card".equals(acc.getAccountType()) ? "credit_card"
                                : "savings".equals(acc.getAccountType()) ? "savings"
                                : "account_balance";
                boolean pos = acc.getBalance().compareTo(BigDecimal.ZERO) >= 0;
        %>
        <div class="card" style="display:flex;flex-direction:column;gap:14px;">
            <div class="acc-card-top">
                <div class="acc-big-icon"><span class="material-icons"><%= iconName %></span></div>
                <div>
                    <div class="acc-name"><%= acc.getAccountName() %></div>
                    <span class="acc-type-badge"><%= acc.getAccountType().replace("_"," ") %></span>
                </div>
            </div>
            <div class="acc-balance-row">
                <span class="acc-balance-label">Balance (<%= acc.getCurrency() %>)</span>
                <span class="acc-balance-val <%= pos ? "positive" : "negative" %>"><%= nf.format(acc.getBalance()) %></span>
            </div>
        </div>
        <% } } %>
    </div>

    <!-- Add Account Form -->
   <div style="display:flex; justify-content:center;">
    <div class="add-acc-card" style="width:500px;">
        <h3>+ Add New Account</h3>
        <form action="<%= request.getContextPath() %>/accounts" method="post">
            <input type="hidden" name="action" value="add">
            <div class="form-grid">
                <div class="form-group">
                    <label>Account Name</label>
                    <input type="text" name="accountName" placeholder="e.g. My Savings" required>
                </div>
                <div class="form-group">
                    <label>Account Type</label>
                    <select name="accountType">
                        <option value="bank">Bank Account</option>
                        <option value="wallet">Wallet</option>
                        <option value="savings">Savings</option>
                        <option value="credit_card">Credit Card</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Opening Balance</label>
                    <input type="number" name="balance" step="0.01" value="0.00">
                </div>
                <div class="form-group">
                    <label>Currency</label>
                    <select name="currency">
                        <option value="USD">USD - $</option>
                        <option value="EUR">EUR - €</option>
                        <option value="GBP">GBP - £</option>
                        <option value="INR">INR - ₹</option>
                    </select>
                </div>
            </div>
            <button type="submit" class="btn-add">Add Account</button>
        </form>
    </div>
</main>

</body>
</html>
