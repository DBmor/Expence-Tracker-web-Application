-- ============================================
-- EXPENSE TRACKER DATABASE SCHEMA
-- MySQL 5.7+ | NetBeans 8.2 + JSP/Servlets
-- ============================================

CREATE DATABASE IF NOT EXISTS expense_tracker;
USE expense_tracker;

-- ----------------------
-- USERS TABLE
-- ----------------------
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------
-- ACCOUNTS TABLE
-- ----------------------
CREATE TABLE accounts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    account_name VARCHAR(100) NOT NULL,
    account_type ENUM('wallet','bank','credit_card','savings') DEFAULT 'bank',
    balance DECIMAL(15,2) DEFAULT 0.00,
    currency VARCHAR(10) DEFAULT 'USD',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ----------------------
-- CATEGORIES TABLE
-- ----------------------
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    category_type ENUM('income','expense') NOT NULL,
    icon VARCHAR(50) DEFAULT 'label',
    color VARCHAR(20) DEFAULT '#2f8bd6',
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ----------------------
-- TRANSACTIONS TABLE
-- ----------------------
CREATE TABLE transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    account_id INT NOT NULL,
    category_id INT NOT NULL,
    transaction_type ENUM('income','expense') NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    description VARCHAR(255),
    transaction_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (account_id) REFERENCES accounts(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- ----------------------
-- BUDGETS TABLE
-- ----------------------
CREATE TABLE budgets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    category_id INT NOT NULL,
    budget_limit DECIMAL(15,2) NOT NULL,
    spent_amount DECIMAL(15,2) DEFAULT 0.00,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
);

-- ----------------------
-- SAMPLE DATA
-- ----------------------
INSERT INTO users (username, email, password, full_name)
VALUES ('demo', 'demo@example.com', 'demo123', 'Demo User');

INSERT INTO accounts (user_id, account_name, account_type, balance, currency) VALUES
(1, 'Wallet',       'wallet',      90.24,     'USD'),
(1, 'Bank Account', 'bank',        13537.47,  'USD'),
(1, 'Credit Card',  'credit_card', -249.00,   'USD');

INSERT INTO categories (user_id, category_name, category_type, icon, color) VALUES
(1, 'Salary',        'income',  'work',             '#4CAF50'),
(1, 'Freelance',     'income',  'laptop',           '#8BC34A'),
(1, 'Food',          'expense', 'restaurant',       '#F44336'),
(1, 'Eating Out',    'expense', 'fastfood',         '#FF5722'),
(1, 'Shopping',      'expense', 'shopping_cart',    '#E91E63'),
(1, 'Entertainment', 'expense', 'movie',            '#9C27B0'),
(1, 'Transport',     'expense', 'directions_car',   '#FF9800'),
(1, 'Fuel',          'expense', 'local_gas_station','#FFC107'),
(1, 'Bar',           'expense', 'local_bar',        '#795548'),
(1, 'Pets',          'expense', 'pets',             '#009688');

INSERT INTO transactions (user_id, account_id, category_id, transaction_type, amount, description, transaction_date) VALUES
(1, 1, 9, 'expense',  2.00,  'Bar drink',            '2026-04-05'),
(1, 1, 6, 'expense',  8.00,  'Netflix',              '2026-04-04'),
(1, 3, 4, 'expense',  16.00, 'Lunch',                '2026-04-04'),
(1, 3, 5, 'expense',  50.00, 'Pet food & supplies',  '2026-04-03'),
(1, 2, 1, 'income',   1452.00,'Monthly salary',      '2026-03-01'),
(1, 1, 7, 'expense',  30.00, 'Bus pass',             '2026-03-15'),
(1, 3, 3, 'expense',  45.00, 'Groceries',            '2026-03-20');

INSERT INTO budgets (user_id, category_id, budget_limit, spent_amount, start_date, end_date) VALUES
(1, 6, 30.00,  8.00,  '2026-04-01', '2026-04-30'),
(1, 4, 100.00, 16.00, '2026-04-01', '2026-04-30'),
(1, 8, 80.00,  20.00, '2026-04-01', '2026-04-30');
