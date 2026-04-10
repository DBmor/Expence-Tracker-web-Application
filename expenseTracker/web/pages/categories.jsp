<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ page import="java.util.List" %>
        <%@ page import="com.expense.model.Category" %>
            <% if (session.getAttribute("userId")==null) { response.sendRedirect(request.getContextPath() + "/login" );
                return; } List<Category> categories = (List<Category>) request.getAttribute("categories");
                    %>
                    <!DOCTYPE html>
                    <html lang="en">

                    <head>
                        <meta charset="UTF-8">
                        <title>Fast Budget — Categories</title>
                        <link
                            href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap"
                            rel="stylesheet">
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
                                <a href="<%= request.getContextPath() %>/dashboard" class="nav-item"><span
                                        class="material-icons">dashboard</span><span>Overview</span></a>
                                <a href="<%= request.getContextPath() %>/transaction" class="nav-item"><span
                                        class="material-icons">swap_horiz</span><span>Transactions</span></a>
                                <a href="<%= request.getContextPath() %>/accounts" class="nav-item"><span
                                        class="material-icons">account_balance</span><span>Accounts</span></a>
                                <a href="<%= request.getContextPath() %>/budgets" class="nav-item"><span
                                        class="material-icons">pie_chart</span><span>Budgets</span></a>
                                <a href="<%= request.getContextPath() %>/categories" class="nav-item active"><span
                                        class="material-icons">category</span><span>Categories</span></a>
                                <a href="<%= request.getContextPath() %>/logout" class="nav-item"
                                    style="margin-top:auto;color:#f44336"><span
                                        class="material-icons">logout</span><span>Logout</span></a>
                            </nav>
                        </aside>

                        <header class="topbar">
                            <div class="topbar-left">
                                <span class="material-icons topbar-menu">menu</span>
                                <span class="topbar-title">Categories</span>
                            </div>
                            <div class="topbar-right">
                                <span class="user-name">
                                    <%= session.getAttribute("fullName") %>
                                </span>
                            </div>
                        </header>

                        <main class="main-content">
                            <div class="page-title">Categories</div>

                            <div class="two-col">

                                <!-- Category List -->
                                <div class="card">
                                    <h3>All Categories</h3>

                                    <div class="cat-section-title">Income</div>
                                    <div class="cat-grid">
                                        <% if (categories !=null) { for (Category c : categories) { if
                                            (!"income".equals(c.getCategoryType())) continue; %>
                                            <div class="cat-chip">
                                                <div class="c-icon" style="background:<%= c.getColor() %>22">
                                                    <span class="material-icons" style="color:<%= c.getColor() %>">
                                                        <%= c.getIcon() %>
                                                    </span>
                                                </div>
                                                <span class="c-name">
                                                    <%= c.getCategoryName() %>
                                                </span>
                                                <form action="<%= request.getContextPath() %>/categories" method="post"
                                                    style="margin:0">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<%= c.getId() %>">
                                                    <button type="submit" class="c-del"
                                                        onclick="return confirm('Delete category?')">
                                                        <span class="material-icons">close</span>
                                                    </button>
                                                </form>
                                            </div>
                                            <% } } %>
                                    </div>

                                    <div class="cat-section-title">Expense</div>
                                    <div class="cat-grid">
                                        <% if (categories !=null) { for (Category c : categories) { if
                                            (!"expense".equals(c.getCategoryType())) continue; %>
                                            <div class="cat-chip">
                                                <div class="c-icon" style="background:<%= c.getColor() %>22">
                                                    <span class="material-icons" style="color:<%= c.getColor() %>">
                                                        <%= c.getIcon() %>
                                                    </span>
                                                </div>
                                                <span class="c-name">
                                                    <%= c.getCategoryName() %>
                                                </span>
                                                <form action="<%= request.getContextPath() %>/categories" method="post"
                                                    style="margin:0">
                                                    <input type="hidden" name="action" value="delete">
                                                    <input type="hidden" name="id" value="<%= c.getId() %>">
                                                    <button type="submit" class="c-del"
                                                        onclick="return confirm('Delete category?')">
                                                        <span class="material-icons">close</span>
                                                    </button>
                                                </form>
                                            </div>
                                            <% } } %>
                                    </div>
                                </div>

                                <!-- Add Category Form -->
                                <div class="card">
                                    <h3>+ New Category</h3>
                                    <form action="<%= request.getContextPath() %>/categories" method="post"
                                        id="catForm">
                                        <input type="hidden" name="action" value="add">
                                        <input type="hidden" name="icon" id="iconInput" value="label">
                                        <input type="hidden" name="color" id="colorInput" value="#2f8bd6">

                                        <div class="form-group">
                                            <label>Name</label>
                                            <input type="text" name="categoryName" placeholder="e.g. Rent" required>
                                        </div>
                                        <div class="form-group">
                                            <label>Type</label>
                                            <select name="categoryType">
                                                <option value="expense">Expense</option>
                                                <option value="income">Income</option>
                                            </select>
                                        </div>
                                        <div class="form-group">
                                            <label>Color</label>
                                            <div class="color-row" id="colorRow">
                                                <% String[]
                                                    colors={"#2f8bd6","#4caf50","#f44336","#ff9800","#9c27b0","#e91e63","#00bcd4","#795548","#607d8b","#ff5722","#8bc34a","#ffc107"};
                                                    for (String col : colors) { %>
                                                    <div class="color-swatch <%= " #2f8bd6".equals(col) ? "selected"
                                                        : "" %>"
                                                        style="background:<%= col %>"
                                                            onclick="selectColor(this, '<%= col %>')"></div>
                                                    <% } %>
                                            </div>
                                        </div>
                                        <div class="form-group">
                                            <label>Icon</label>
                                            <div class="icon-grid" id="iconGrid">
                                                <% String[]
                                                    icons={"label","restaurant","fastfood","shopping_cart","movie","directions_car","local_gas_station","local_bar","pets","work","laptop","savings","flight","fitness_center","home","school","medical_services","wifi","phone_android","sports_esports","coffee","cake","music_note","book"};
                                                    for (String ico : icons) { %>
                                                    <div class="icon-btn <%= " label".equals(ico) ? "selected" : "" %>"
                                                        onclick="selectIcon(this, '<%= ico %>')">
                                                            <span class="material-icons">
                                                                <%= ico %>
                                                            </span>
                                                    </div>
                                                    <% } %>
                                            </div>
                                        </div>
                                        <button type="submit" class="btn-add">Add Category</button>
                                    </form>
                                </div>

                            </div>
                        </main>

                        <script>
<% if (session.getAttribute("categoryError") != null) { %>
                                alert("<%= session.getAttribute("categoryError") %>");
    <% session.removeAttribute("categoryError"); %>
<% } %>
                                function selectColor(el, color) {
                                    document.querySelectorAll('.color-swatch').forEach(s => s.classList.remove('selected'));
                                    el.classList.add('selected');
                                    document.getElementById('colorInput').value = color;
                                }
                            function selectIcon(el, icon) {
                                document.querySelectorAll('.icon-btn').forEach(b => b.classList.remove('selected'));
                                el.classList.add('selected');
                                document.getElementById('iconInput').value = icon;
                            }
                        </script>

                    </body>

                    </html>