<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.math.BigDecimal, java.text.NumberFormat, java.util.Locale" %>
<%@ page import="com.expense.model.Transaction, com.expense.model.Account, com.expense.model.Budget" %>
<%
    // ── Guard ─────────────────────────────────────────────────────
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    List<Account>     accounts     = (List<Account>)     request.getAttribute("accounts");
    List<Transaction> transactions = (List<Transaction>) request.getAttribute("transactions");
    List<Budget>      budgets      = (List<Budget>)      request.getAttribute("budgets");

    BigDecimal totalBalance    = (BigDecimal) request.getAttribute("totalBalance");
    BigDecimal creditCardTotal = (BigDecimal) request.getAttribute("creditCardTotal");
    BigDecimal netBalance      = (BigDecimal) request.getAttribute("netBalance");

    BigDecimal thisMonthIncome  = (BigDecimal) request.getAttribute("thisMonthIncome");
    BigDecimal thisMonthExpense = (BigDecimal) request.getAttribute("thisMonthExpense");
    BigDecimal thisMonthBalance = thisMonthIncome.subtract(thisMonthExpense);

    BigDecimal lastMonthIncome  = (BigDecimal) request.getAttribute("lastMonthIncome");
    BigDecimal lastMonthExpense = (BigDecimal) request.getAttribute("lastMonthExpense");
    BigDecimal lastMonthBalance = lastMonthIncome.subtract(lastMonthExpense);

    NumberFormat nf = NumberFormat.getNumberInstance(Locale.US);
    nf.setMinimumFractionDigits(2);
    nf.setMaximumFractionDigits(2);

    String chartLabels = (String) request.getAttribute("chartLabels");
    String chartExpense = (String) request.getAttribute("chartExpense");
    String chartIncome = (String) request.getAttribute("chartIncome");
    String chartBalance = (String) request.getAttribute("chartBalance");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Fast Budget — Dashboard</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/dashboard.css">
</head>
<body>

<!-- ═══════════════════════════════════════════════════════════
     SIDEBAR
═══════════════════════════════════════════════════════════ -->
<aside class="sidebar">
    <div class="sidebar-header">
        <div class="app-icon"><span class="material-icons">account_balance_wallet</span></div>
        <span class="app-name">Fast Budget</span>
    </div>
    <nav class="sidebar-nav">
        <a href="<%= request.getContextPath() %>/dashboard" class="nav-item active">
            <span class="material-icons">dashboard</span><span>Overview</span>
        </a>
        <a href="<%= request.getContextPath() %>/transaction" class="nav-item">
            <span class="material-icons">swap_horiz</span><span>Transactions</span>
        </a>
        
        <a href="<%= request.getContextPath() %>/accounts" class="nav-item">
            <span class="material-icons">account_balance</span><span>Accounts</span>
        </a>
      
        <a href="<%= request.getContextPath() %>/budgets" class="nav-item">
            <span class="material-icons">pie_chart</span><span>Budgets</span>
        </a>
        
        <a href="<%= request.getContextPath() %>/categories" class="nav-item">
            <span class="material-icons">category</span><span>Categories</span>
        </a>
        <a href="<%= request.getContextPath() %>/logout" class="nav-item" style="margin-top:auto; color:#f44336">
            <span class="material-icons">logout</span><span>Logout</span>
        </a>
    </nav>
</aside>

<!-- ═══════════════════════════════════════════════════════════
     TOP HEADER
═══════════════════════════════════════════════════════════ -->
<header class="topbar">
    <div class="topbar-left">
        <span class="material-icons topbar-menu">menu</span>
        <span class="topbar-title">Overview</span>
    </div>
    <div class="topbar-center">
        <a href="#" class="quick-start">Quick start guide</a>
    </div>
    <div class="topbar-right">
        <span class="user-name"><%= session.getAttribute("fullName") %></span>
        <span class="material-icons topbar-more">more_vert</span>
    </div>
</header>

<!-- ═══════════════════════════════════════════════════════════
     MAIN CONTENT
═══════════════════════════════════════════════════════════ -->
<main class="main-content">
    <div class="dashboard-grid">

        <!-- ── Summary Card ─────────────────────────────────── -->
        <div class="card summary-card">
            <div class="card-header"><h3>Summary</h3></div>
            <div class="summary-rows">
                <div class="summary-row">
                    <span class="summary-label">Balance</span>
                    <span class="amount positive"><%= nf.format(totalBalance) %></span>
                </div>
                <div class="summary-row">
                    <span class="summary-label">Credit cards</span>
                    <span class="amount negative"><%= nf.format(creditCardTotal) %></span>
                </div>
                <div class="divider"></div>
                <div class="summary-row">
                    <span class="summary-label"><strong>Total balance</strong></span>
                    <span class="amount positive"><strong><%= nf.format(netBalance) %></strong></span>
                </div>
            </div>
        </div>

        <!-- ── This Month Card ──────────────────────────────── -->
        <div class="card month-card">
            <div class="card-header"><h3>This Month</h3></div>
            <div class="month-chart-wrap">
                <canvas id="thisMonthChart"></canvas>
                <div class="chart-center-label negative">
                    <span class="chart-total"><%= nf.format(thisMonthBalance) %></span>
                </div>
            </div>
            <div class="month-stats">
                <div class="stat">
                    <span class="stat-label">Income</span>
                    <span class="amount positive"><%= nf.format(thisMonthIncome) %></span>
                </div>
                <div class="stat">
                    <span class="stat-label">Expenses</span>
                    <span class="amount negative">-<%= nf.format(thisMonthExpense) %></span>
                </div>
            </div>
        </div>

        <!-- ── Last Month Card ──────────────────────────────── -->
        <div class="card month-card">
            <div class="card-header"><h3>Last Month</h3></div>
            <div class="month-chart-wrap">
                <canvas id="lastMonthChart"></canvas>
                <div class="chart-center-label positive">
                    <span class="chart-total"><%= nf.format(lastMonthBalance) %></span>
                </div>
            </div>
            <div class="month-stats">
                <div class="stat">
                    <span class="stat-label">Income</span>
                    <span class="amount positive"><%= nf.format(lastMonthIncome) %></span>
                </div>
                <div class="stat">
                    <span class="stat-label">Expenses</span>
                    <span class="amount negative">-<%= nf.format(lastMonthExpense) %></span>
                </div>
            </div>
        </div>

        <!-- ── Accounts Card ────────────────────────────────── -->
        <div class="card accounts-card">
            <div class="card-header">
                <h3>Accounts</h3>
                <span class="material-icons card-menu">more_vert</span>
            </div>
            <% if (accounts != null) {
                for (Account acc : accounts) {
                    String iconName = "wallet".equals(acc.getAccountType()) ? "account_balance_wallet"
                                    : "credit_card".equals(acc.getAccountType()) ? "credit_card"
                                    : "account_balance";
            %>
            <div class="account-row">
                <div class="account-icon">
                    <span class="material-icons"><%= iconName %></span>
                </div>
                <div class="account-info">
                    <div class="account-name"><%= acc.getAccountName() %></div>
                    <div class="account-type"><%= acc.getCurrency() %></div>
                </div>
                <div class="account-balance <%= acc.getBalance().compareTo(BigDecimal.ZERO) >= 0 ? "positive" : "negative" %>">
                    <%= nf.format(acc.getBalance()) %>
                </div>
            </div>
            <% } } %>
        </div>

        <!-- ── Balance Line Chart ───────────────────────────── -->
        <div class="card chart-card wide">
            <div class="card-header"><h3>Balance Over Time</h3></div>
            <canvas id="balanceChart"></canvas>
        </div>

        <!-- ── Weekly Bar Chart ─────────────────────────────── -->
        <div class="card chart-card">
            <div class="card-header"><h3>Weekly Expenses</h3></div>
            <canvas id="weeklyChart"></canvas>
        </div>

        <!-- ── Transactions Card ────────────────────────────── -->
        <div class="card transactions-card wide">
            <div class="card-header">
                <h3>Transactions</h3>
                <a href="<%= request.getContextPath() %>/transaction" class="view-all">View all</a>
            </div>
            <div class="transactions-list">
                <% if (transactions != null) {
                    int shown = 0;
                    for (Transaction t : transactions) {
                        if (shown++ >= 8) break;
                        boolean isExpense = "expense".equals(t.getTransactionType());
                %>
                <div class="transaction-row">
                    <div class="txn-icon" style="background:<%= t.getColor() %>22; color:<%= t.getColor() %>">
                        <span class="material-icons"><%= t.getIcon() %></span>
                    </div>
                    <div class="txn-info">
                        <div class="txn-category"><%= t.getCategoryName() %></div>
                        <div class="txn-account"><%= t.getAccountName() %></div>
                    </div>
                    <div class="txn-right">
                        <div class="txn-amount <%= isExpense ? "negative" : "positive" %>">
                            <%= isExpense ? "-" : "+" %><%= nf.format(t.getAmount()) %>
                        </div>
                        <div class="txn-date"><%= t.getTransactionDate() %></div>
                    </div>
                    <div style="display:flex; gap:8px;">
                        <button type="button" class="btn-edit" title="Edit"
                                onclick="openEditModal(<%= t.getId() %>, '<%= t.getTransactionType() %>', <%= t.getAmount() %>, <%= t.getAccountId() %>, <%= t.getCategoryId() %>, '<%= t.getTransactionDate() %>', '<%= t.getDescription() != null ? t.getDescription().replace("'", "\\'") : "" %>')">
                            <span class="material-icons">edit</span>
                        </button>
                        <form action="<%= request.getContextPath() %>/transaction" method="post" style="margin:0">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%= t.getId() %>">
                            <button type="submit" class="btn-delete" title="Delete"
                                    onclick="return confirm('Delete this transaction?')">
                                <span class="material-icons">delete_outline</span>
                            </button>
                        </form>
                    </div>
                </div>
                <% } } %>
            </div>
        </div>

        <!-- ── Budgets Card ──────────────────────────────────── -->
        <div class="card budgets-card wide">
            <div class="card-header">
                <h3>Budgets</h3>
                <a href="<%= request.getContextPath() %>/budgets" class="view-all">View all</a>
            </div>
            <div class="budgets-grid">
            <% if (budgets != null) {
                int shownBudgets = 0;
                for (Budget b : budgets) {
                    if (shownBudgets++ >= 4) break;
                    int pct = b.getProgressPercent();
                    String barColor = pct > 80 ? "#f44336" : pct > 60 ? "#ff9800" : "#4caf50";
            %>
            <div class="budget-row">
                <div class="budget-icon" style="color:<%= b.getColor() %>">
                    <span class="material-icons"><%= b.getIcon() %></span>
                </div>
                <div class="budget-info">
                    <div class="budget-name"><%= b.getCategoryName() %></div>
                    <div class="budget-dates"><%= b.getStartDate() %> → <%= b.getEndDate() %></div>
                    <div class="budget-bar-wrap">
                        <div class="budget-bar" style="width:<%= pct %>%; background:<%= barColor %>"></div>
                    </div>
                </div>
                <div class="budget-amounts">
                    <div class="budget-spent negative">-<%= nf.format(b.getSpentAmount()) %></div>
                    <div class="budget-limit">/ <%= nf.format(b.getBudgetLimit()) %></div>
                    <div class="budget-pct"><%= pct %>%</div>
                </div>
            </div>
            <% } } %>
            </div>
        </div>

    </div><!-- /dashboard-grid -->
</main>

<!-- ═══════════════════════════════════════════════════════════
     FLOATING ACTION BUTTONS
═══════════════════════════════════════════════════════════ -->
<div class="fab-wrap">
    <button class="fab fab-income" onclick="openModal('income')" title="Add Income">
        <span class="material-icons">add</span>
    </button>
    <button class="fab fab-expense" onclick="openModal('expense')" title="Add Expense">
        <span class="material-icons">remove</span>
    </button>
</div>

<!-- ═══════════════════════════════════════════════════════════
     ADD TRANSACTION MODAL
═══════════════════════════════════════════════════════════ -->
<div class="modal-overlay" id="txnModal">
    <div class="modal">
        <div class="modal-header">
            <h3 id="modalTitle">Add Expense</h3>
            <button class="modal-close" onclick="closeModal()">
                <span class="material-icons">close</span>
            </button>
        </div>
        <form action="<%= request.getContextPath() %>/transaction" method="post" class="modal-form">
            <input type="hidden" name="action" value="add">
            <input type="hidden" name="transactionType" id="txnType" value="expense">

            <div class="form-group">
                <label>Amount</label>
                <input type="number" name="amount" step="0.01" min="0.01" required placeholder="0.00">
            </div>

            <div class="form-group">
                <label>Account</label>
                <select name="accountId" required>
                    <% if (accounts != null) {
                        for (Account a : accounts) { %>
                    <option value="<%= a.getId() %>"><%= a.getAccountName() %></option>
                    <% } } %>
                </select>
            </div>

            <div class="form-group" id="expenseCatGroup">
                <label>Category</label>
                <select name="categoryId" id="expenseCatSelect" required>
                    <%
                        com.expense.dao.CategoryDAO catDAO = new com.expense.dao.CategoryDAO();
                        int uid = (int) session.getAttribute("userId");
                        List<com.expense.model.Category> expCats = catDAO.getCategoriesByType(uid, "expense");
                        for (com.expense.model.Category c : expCats) { %>
                    <option value="<%= c.getId() %>"><%= c.getCategoryName() %></option>
                    <% } %>
                </select>
            </div>

            <div class="form-group" id="incomeCatGroup" style="display:none">
                <label>Category</label>
                <select name="categoryId" id="incomeCatSelect">
                    <%
                        List<com.expense.model.Category> incCats = catDAO.getCategoriesByType(uid, "income");
                        for (com.expense.model.Category c : incCats) { %>
                    <option value="<%= c.getId() %>"><%= c.getCategoryName() %></option>
                    <% } %>
                </select>
            </div>

            <div class="form-group">
                <label>Date</label>
                <input type="date" name="transactionDate" required
                       value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
            </div>

            <div class="form-group">
                <label>Description</label>
                <input type="text" name="description" placeholder="Optional note">
            </div>

            <div class="modal-actions">
                <button type="button" class="btn-cancel" onclick="closeModal()">Cancel</button>
                <button type="submit" class="btn-save" id="saveBtn">Save Expense</button>
            </div>
        </form>
    </div>
</div>

<script src="<%= request.getContextPath() %>/js/dashboard.js"></script>
<script>
<% if (session.getAttribute("budgetError") != null) { %>
    alert("<%= session.getAttribute("budgetError") %>");
    <% session.removeAttribute("budgetError"); %>
<% } %>

// ── Chart Data from Server ──────────────────────────────────────
const thisMonthIncome  = <%= thisMonthIncome %>;
const thisMonthExpense = <%= thisMonthExpense %>;
const lastMonthIncome  = <%= lastMonthIncome %>;
const lastMonthExpense = <%= lastMonthExpense %>;

const cLabels = <%= chartLabels != null ? chartLabels : "[]" %>;
const cExpense = <%= chartExpense != null ? chartExpense : "[]" %>;
const cIncome = <%= chartIncome != null ? chartIncome : "[]" %>;
const cBalance = <%= chartBalance != null ? chartBalance : "[]" %>;

initCharts(thisMonthIncome, thisMonthExpense, lastMonthIncome, lastMonthExpense, cLabels, cExpense, cIncome, cBalance);
</script>

</body>
</html>
