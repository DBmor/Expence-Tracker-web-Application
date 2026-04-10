# Fast Budget — Expense Tracker
### NetBeans 8.2 + JSP/Servlets + MySQL

---

## 📁 Project Structure

```
ExpenseTracker/
├── database/
│   └── schema.sql                  ← Run this first in MySQL
│
├── src/java/com/expense/
│   ├── model/
│   │   ├── Transaction.java
│   │   ├── Account.java
│   │   ├── Category.java
│   │   └── Budget.java
│   ├── dao/
│   │   ├── TransactionDAO.java
│   │   ├── AccountDAO.java
│   │   ├── CategoryDAO.java
│   │   └── BudgetDAO.java
│   ├── servlet/
│   │   ├── DashboardServlet.java   ← /dashboard
│   │   ├── TransactionServlet.java ← /transaction
│   │   ├── LoginServlet.java       ← /login
│   │   └── LogoutServlet.java      ← /logout
│   └── util/
│       └── DBConnection.java       ← Edit DB credentials here
│
└── web/
    ├── index.jsp                   ← Auto-redirects to login/dashboard
    ├── login.jsp
    ├── pages/
    │   ├── dashboard.jsp
    │   ├── transactions.jsp
    │   └── error.jsp
    ├── css/
    │   └── dashboard.css
    ├── js/
    │   └── dashboard.js
    └── WEB-INF/
        └── web.xml
```

---

## ⚙️ Setup Instructions

### Step 1 — MySQL Database

1. Open **MySQL Workbench** or **phpMyAdmin**
2. Run the file: `database/schema.sql`
3. This creates the `expense_tracker` database with tables + sample data

### Step 2 — Edit DB Credentials

Open `src/java/com/expense/util/DBConnection.java` and update:

```java
private static final String URL      = "jdbc:mysql://localhost:3306/expense_tracker";
private static final String USER     = "root";
private static final String PASSWORD = "your_password_here";
```

### Step 3 — NetBeans Project Setup

1. Open **NetBeans 8.2**
2. Go to **File → New Project → Java Web → Web Application**
3. Name it: `ExpenseTracker`
4. Server: **Apache Tomcat 8.x** (or GlassFish)
5. Click **Finish**

### Step 4 — Copy Source Files

Copy folders into your NetBeans project:
- `src/java/com/expense/` → into `src/java/`
- `web/` files → into `web/`

### Step 5 — Add MySQL JDBC Driver

1. Download **mysql-connector-java-5.1.x.jar** from mysql.com
2. In NetBeans: Right-click **Libraries → Add JAR/Folder**
3. Select the downloaded `.jar` file

### Step 6 — Run

1. Right-click project → **Clean and Build**
2. Right-click project → **Run**
3. Browser opens at: `http://localhost:8080/ExpenseTracker/`

---

## 🔐 Demo Login

| Field    | Value     |
|----------|-----------|
| Username | `demo`    |
| Password | `demo123` |

---

## 🌐 URL Routes

| URL                     | Description           |
|-------------------------|-----------------------|
| `/`                     | Redirects to login    |
| `/login`                | Login page            |
| `/logout`               | Clears session        |
| `/dashboard`            | Main overview         |
| `/transaction`          | Add / list transactions |

---

## 📦 Dependencies

| Library             | Version  | Purpose          |
|---------------------|----------|------------------|
| mysql-connector-java | 5.1.x   | MySQL JDBC       |
| Chart.js            | 4.4.0    | Charts (CDN)     |
| Google Fonts        | Poppins  | Typography (CDN) |
| Material Icons      | Latest   | Icons (CDN)      |

> Chart.js and fonts load from CDN — internet connection required.

---

## 🧩 Features

- ✅ Login / Logout with session management
- ✅ Dashboard with summary cards
- ✅ Donut charts (this month / last month)
- ✅ Balance line chart
- ✅ Weekly expense bar chart
- ✅ Accounts with real balances
- ✅ Transaction list with delete
- ✅ Budget progress bars
- ✅ Add income/expense via FAB buttons or Transactions page
- ✅ Auto balance update on add transaction

---

## 🔧 Common Issues

| Problem | Fix |
|---------|-----|
| `ClassNotFoundException: com.mysql.jdbc.Driver` | Add mysql-connector JAR to Libraries |
| `Access denied for user 'root'` | Check password in `DBConnection.java` |
| `Unknown database 'expense_tracker'` | Run `schema.sql` in MySQL first |
| Page shows blank | Check Tomcat console for stack trace |
| 404 on `/dashboard` | Make sure Servlets compiled successfully |
