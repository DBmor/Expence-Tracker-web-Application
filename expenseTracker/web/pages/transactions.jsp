<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, java.math.BigDecimal, java.text.NumberFormat, java.util.Locale" %>
<%@ page import="com.expense.model.Transaction, com.expense.model.Account, com.expense.model.Category" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    List<Account>  accounts  = (List<Account>)  request.getAttribute("accounts");
    List<Category> expCats   = (List<Category>) request.getAttribute("expenseCategories");
    List<Category> incCats   = (List<Category>) request.getAttribute("incomeCategories");
    NumberFormat   nf        = NumberFormat.getNumberInstance(Locale.US);
    nf.setMinimumFractionDigits(2);
    nf.setMaximumFractionDigits(2);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Fast Budget — Transactions</title>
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
    <a href="<%= request.getContextPath() %>/dashboard" class="nav-item">
        <span class="material-icons">dashboard</span><span>Overview</span>
    </a>

    <a href="<%= request.getContextPath() %>/transaction" class="nav-item active">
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

    <a href="<%= request.getContextPath() %>/logout" class="nav-item" style="margin-top:auto;color:#f44336">
        <span class="material-icons">logout</span><span>Logout</span>
    </a>
</nav>
</aside>

<header class="topbar">
    <div class="topbar-left">
        <span class="material-icons topbar-menu">menu</span>
        <span class="topbar-title">Transactions</span>
    </div>
    <div class="topbar-right">
        <span class="user-name"><%= session.getAttribute("fullName") %></span>
    </div>
</header>

<main class="main-content">
    <div class="txn-page-header">
        <h2>Manage Transactions</h2>
    </div>

    <div class="add-txn-forms">
        <!-- Add Income -->
        <div class="form-card income">
            <h3>+ Add Income</h3>
            <form action="<%= request.getContextPath() %>/transaction" method="post">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="transactionType" value="income">
                <div class="form-row">
                    <div class="form-group">
                        <label>Amount</label>
                        <input type="number" name="amount" step="0.01" min="0.01" required placeholder="0.00">
                    </div>
                    <div class="form-group">
                        <label>Account</label>
                        <select name="accountId" required>
                            <% for (Account a : accounts) { %>
                            <option value="<%= a.getId() %>"><%= a.getAccountName() %></option>
                            <% } %>
                        </select>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Category</label>
                        <select name="categoryId" required>
                            <% for (Category c : incCats) { %>
                            <option value="<%= c.getId() %>"><%= c.getCategoryName() %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Date</label>
                        <input type="date" name="transactionDate" required
                               value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
                    </div>
                </div>
                <div class="form-group">
                    <label>Description</label>
                    <input type="text" name="description" placeholder="Optional">
                </div>
                <button type="submit" class="btn-submit income">Save Income</button>
            </form>
        </div>

        <!-- Add Expense -->
        <div class="form-card expense">
            <h3>- Add Expense</h3>
            <form action="<%= request.getContextPath() %>/transaction" method="post">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="transactionType" value="expense">
                <div class="form-row">
                    <div class="form-group">
                        <label>Amount</label>
                        <input type="number" name="amount" step="0.01" min="0.01" required placeholder="0.00">
                    </div>
                    <div class="form-group">
                        <label>Account</label>
                        <select name="accountId" required>
                            <% for (Account a : accounts) { %>
                            <option value="<%= a.getId() %>"><%= a.getAccountName() %></option>
                            <% } %>
                        </select>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Category</label>
                        <select name="categoryId" required>
                            <% for (Category c : expCats) { %>
                            <option value="<%= c.getId() %>"><%= c.getCategoryName() %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Date</label>
                        <input type="date" name="transactionDate" required
                               value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
                    </div>
                </div>
                <div class="form-group">
                    <label>Description</label>
                    <input type="text" name="description" placeholder="Optional">
                </div>
                <button type="submit" class="btn-submit expense">Save Expense</button>
            </form>
        </div>
    </div>

    <!-- Transaction History -->
    <div class="all-txn-card">
        <h3>All Transactions</h3>
        <%
            com.expense.dao.TransactionDAO txDAO = new com.expense.dao.TransactionDAO();
            int uid2 = (int) session.getAttribute("userId");
            List<Transaction> allTxn = txDAO.getTransactionsByUser(uid2);
        %>
        <table class="txn-table">
            <thead>
                <tr>
                    <th>Category</th>
                    <th>Account</th>
                    <th>Description</th>
                    <th>Date</th>
                    <th>Amount</th>
                    <th></th>
                </tr>
            </thead>
            <tbody>
                <% for (Transaction t : allTxn) {
                    boolean isExp = "expense".equals(t.getTransactionType()); %>
                <tr>
                    <td>
                        <div style="display:flex;align-items:center;gap:8px">
                            <span class="material-icons" style="font-size:18px;color:<%= t.getColor() %>"><%= t.getIcon() %></span>
                            <%= t.getCategoryName() %>
                        </div>
                    </td>
                    <td><%= t.getAccountName() %></td>
                    <td style="color:#888"><%= t.getDescription() != null ? t.getDescription() : "—" %></td>
                    <td style="color:#888"><%= t.getTransactionDate() %></td>
                    <td class="<%= isExp ? "negative" : "positive" %>" style="font-weight:600">
                        <%= isExp ? "-" : "+" %><%= nf.format(t.getAmount()) %>
                    </td>
                    <td>
                        <div style="display:flex; justify-content: flex-end; gap:8px;">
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
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
    </div>
</main>

<!-- ═══════════════════════════════════════════════════════════
     EDIT TRANSACTION MODAL
═══════════════════════════════════════════════════════════ -->
<div class="modal-overlay" id="txnModal">
    <div class="modal">
        <div class="modal-header">
            <h3 id="modalTitle">Edit Transaction</h3>
            <button class="modal-close" onclick="closeModal()">
                <span class="material-icons">close</span>
            </button>
        </div>
        <form action="<%= request.getContextPath() %>/transaction" method="post" class="modal-form">
            <input type="hidden" name="action" value="edit">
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
                <select name="categoryId" id="expenseCatSelect">
                    <%
                        com.expense.dao.CategoryDAO catDAOModal = new com.expense.dao.CategoryDAO();
                        int uidModal = (int) session.getAttribute("userId");
                        List<com.expense.model.Category> expCatsModal = catDAOModal.getCategoriesByType(uidModal, "expense");
                        for (com.expense.model.Category c : expCatsModal) { %>
                    <option value="<%= c.getId() %>"><%= c.getCategoryName() %></option>
                    <% } %>
                </select>
            </div>

            <div class="form-group" id="incomeCatGroup" style="display:none">
                <label>Category</label>
                <select name="categoryId" id="incomeCatSelect">
                    <%
                        List<com.expense.model.Category> incCatsModal = catDAOModal.getCategoriesByType(uidModal, "income");
                        for (com.expense.model.Category c : incCatsModal) { %>
                    <option value="<%= c.getId() %>"><%= c.getCategoryName() %></option>
                    <% } %>
                </select>
            </div>

            <div class="form-group">
                <label>Date</label>
                <input type="date" name="transactionDate" required>
            </div>

            <div class="form-group">
                <label>Description</label>
                <input type="text" name="description" placeholder="Optional">
            </div>

            <div class="modal-actions">
                <button type="button" class="btn-cancel" onclick="closeModal()">Cancel</button>
                <button type="submit" class="btn-save" id="saveBtn">Save Changes</button>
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
</script>

</body>
</html>
