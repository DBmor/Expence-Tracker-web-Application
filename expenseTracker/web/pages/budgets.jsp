<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.math.BigDecimal, java.text.NumberFormat, java.util.Locale" %>
<%@ page import="com.expense.model.Budget, com.expense.model.Category" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    List<Budget>   budgets    = (List<Budget>)   request.getAttribute("budgets");
    List<Category> categories = (List<Category>) request.getAttribute("categories");
    NumberFormat   nf         = NumberFormat.getNumberInstance(Locale.US);
    nf.setMinimumFractionDigits(2);
    nf.setMaximumFractionDigits(2);
    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Fast Budget — Budgets</title>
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
        <a href="<%= request.getContextPath() %>/accounts"    class="nav-item"><span class="material-icons">account_balance</span><span>Accounts</span></a>
        <a href="<%= request.getContextPath() %>/budgets"     class="nav-item active"><span class="material-icons">pie_chart</span><span>Budgets</span></a>
        <a href="<%= request.getContextPath() %>/categories"  class="nav-item"><span class="material-icons">category</span><span>Categories</span></a>
        <a href="<%= request.getContextPath() %>/logout"      class="nav-item" style="margin-top:auto;color:#f44336"><span class="material-icons">logout</span><span>Logout</span></a>
    </nav>
</aside>

<header class="topbar">
    <div class="topbar-left">
        <span class="material-icons topbar-menu">menu</span>
        <span class="topbar-title">Budgets</span>
    </div>
    <div class="topbar-right">
        <span class="user-name"><%= session.getAttribute("fullName") %></span>
    </div>
</header>

<main class="main-content">
    <div class="page-title">Budget Tracker</div>

    <div class="two-col">

        <!-- Budget List -->
        <div class="card">
            <h3>Active Budgets</h3>
            <% if (budgets == null || budgets.isEmpty()) { %>
            <div class="empty-msg">
                <span class="material-icons" style="font-size:48px;display:block;margin-bottom:12px;">pie_chart</span>
                No budgets yet. Add your first budget →
            </div>
            <% } else {
                for (Budget b : budgets) {
                    int pct = b.getProgressPercent();
                    String barColor = pct > 80 ? "#f44336" : pct > 60 ? "#ff9800" : "#4caf50";
            %>
            <div class="budget-item">
                <div class="bi-top">
                    <div class="bi-icon" style="background:<%= b.getColor() %>22">
                        <span class="material-icons" style="color:<%= b.getColor() %>"><%= b.getIcon() %></span>
                    </div>
                    <div class="bi-info">
                        <div class="bi-name"><%= b.getCategoryName() %></div>
                        <div class="bi-dates"><%= b.getStartDate() %> → <%= b.getEndDate() %></div>
                    </div>
                    <div class="bi-amounts">
                        <div class="bi-spent">-<%= nf.format(b.getSpentAmount()) %></div>
                        <div class="bi-limit">of <%= nf.format(b.getBudgetLimit()) %></div>
                    </div>
                </div>
                <div class="prog-wrap">
                    <div class="prog-bar" style="width:<%= pct %>%;background:<%= barColor %>"></div>
                </div>
                <div class="prog-row">
                    <span><%= pct %>% used</span>
                    <form action="<%= request.getContextPath() %>/budgets" method="post" style="margin:0;display:inline">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="id" value="<%= b.getId() %>">
                        <button type="submit" class="btn-del"
                                onclick="return confirm('Delete this budget?')">
                            <span class="material-icons" style="font-size:16px">delete_outline</span> Delete
                        </button>
                    </form>
                </div>
            </div>
            <% } } %>
        </div>

        <!-- Add Budget Form -->
        <div class="card">
            <h3>+ Create Budget</h3>
            <form action="<%= request.getContextPath() %>/budgets" method="post">
                <input type="hidden" name="action" value="add">
                <div class="form-group">
                    <label>Category</label>
                    <select name="categoryId" required>
                        <option value="">-- Select Category --</option>
                        <% if (categories != null) {
                            for (Category c : categories) { %>
                        <option value="<%= c.getId() %>"><%= c.getCategoryName() %></option>
                        <% } } %>
                    </select>
                </div>
                <div class="form-group">
                    <label>Budget Limit</label>
                    <input type="number" name="budgetLimit" step="0.01" min="1" required placeholder="e.g. 200.00">
                </div>
                <div class="form-group">
                    <label>Budget Month & Year</label>
                    <input type="month" name="budgetMonth" required>
                </div>
                <button type="submit" class="btn-add">Create Budget</button>
            </form>
        </div>

    </div>
</main>

</body>
</html>
