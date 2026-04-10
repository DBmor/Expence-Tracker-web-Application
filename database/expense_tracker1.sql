-- phpMyAdmin SQL Dump
-- version 5.1.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Apr 10, 2026 at 08:11 AM
-- Server version: 10.4.18-MariaDB
-- PHP Version: 8.0.3

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `expense_tracker1`
--

-- --------------------------------------------------------

--
-- Table structure for table `accounts`
--

CREATE TABLE `accounts` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `account_name` varchar(100) NOT NULL,
  `account_type` enum('wallet','bank','credit_card','savings') DEFAULT 'bank',
  `balance` decimal(15,2) DEFAULT 0.00,
  `currency` varchar(10) DEFAULT 'USD',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `accounts`
--

INSERT INTO `accounts` (`id`, `user_id`, `account_name`, `account_type`, `balance`, `currency`, `created_at`) VALUES
(1, 1, 'Wallet', 'wallet', '90.24', 'USD', '2026-04-05 12:08:21'),
(2, 1, 'Bank Account', 'bank', '-25291.53', 'USD', '2026-04-05 12:08:21'),
(3, 1, 'Credit Card', 'credit_card', '-272.00', 'USD', '2026-04-05 12:08:21'),
(4, 2, 'bank', 'bank', '0.00', 'INR', '2026-04-09 19:06:46'),
(5, 3, 'SBI Bank', 'wallet', '188200.04', 'INR', '2026-04-10 03:32:49');

-- --------------------------------------------------------

--
-- Table structure for table `budgets`
--

CREATE TABLE `budgets` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `budget_limit` decimal(15,2) NOT NULL,
  `spent_amount` decimal(15,2) DEFAULT 0.00,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `budgets`
--

INSERT INTO `budgets` (`id`, `user_id`, `category_id`, `budget_limit`, `spent_amount`, `start_date`, `end_date`, `created_at`) VALUES
(1, 1, 9, '200.00', '0.00', '2026-04-05', '2026-04-15', '2026-04-05 15:50:37'),
(2, 1, 4, '200.00', '0.00', '2026-04-09', '2026-05-09', '2026-04-09 06:48:01'),
(3, 1, 4, '200.00', '0.00', '2026-04-09', '2026-05-09', '2026-04-09 06:48:01'),
(4, 1, 3, '300.00', '-20.00', '2026-04-09', '2026-04-24', '2026-04-09 06:48:25'),
(5, 2, 12, '200.00', '0.00', '2026-04-10', '2026-05-10', '2026-04-09 19:08:24'),
(6, 2, 12, '200.00', '0.00', '2026-04-10', '2026-04-29', '2026-04-09 19:08:38'),
(7, 1, 11, '200.00', '0.00', '2026-03-01', '2026-03-31', '2026-04-10 02:00:45'),
(8, 1, 6, '2000.00', '-200.00', '2026-04-01', '2026-04-30', '2026-04-10 02:41:24'),
(10, 3, 17, '4500.00', '0.00', '2026-06-01', '2026-06-30', '2026-04-10 03:27:04'),
(11, 3, 13, '10000.00', '0.00', '2027-02-01', '2027-02-28', '2026-04-10 03:29:27');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `category_name` varchar(100) NOT NULL,
  `category_type` enum('income','expense') NOT NULL,
  `icon` varchar(50) DEFAULT 'label',
  `color` varchar(20) DEFAULT '#2f8bd6'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `user_id`, `category_name`, `category_type`, `icon`, `color`) VALUES
(1, 1, 'Salary', 'income', 'work', '#4CAF50'),
(2, 1, 'Freelance', 'income', 'laptop', '#8BC34A'),
(3, 1, 'Food', 'expense', 'restaurant', '#F44336'),
(4, 1, 'Eating Out', 'expense', 'fastfood', '#FF5722'),
(5, 1, 'Shopping', 'expense', 'shopping_cart', '#E91E63'),
(6, 1, 'Entertainment', 'expense', 'movie', '#9C27B0'),
(7, 1, 'Transport', 'expense', 'directions_car', '#FF9800'),
(8, 1, 'Fuel', 'expense', 'local_gas_station', '#FFC107'),
(9, 1, 'Bar', 'expense', 'local_bar', '#795548'),
(10, 1, 'Pets', 'expense', 'pets', '#009688'),
(11, 1, 'Beauty Maintenance', 'expense', 'fitness_center', '#607d8b'),
(12, 2, 'Food', 'expense', 'restaurant', '#ff9800'),
(13, 3, 'Food', 'expense', 'restaurant', '#2f8bd6'),
(15, 3, 'medical', 'expense', 'label', '#4caf50'),
(16, 3, 'shopping', 'expense', 'book', '#f44336'),
(17, 3, 'Beuty  Maintenance', 'expense', 'label', '#ff9800'),
(18, 3, 'Salary', 'income', 'work', '#4caf50'),
(21, 3, 'Rent of House ', 'income', 'home', '#2f8bd6'),
(22, 3, 'Freelancing', 'income', 'work', '#4caf50');

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `account_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `transaction_type` enum('income','expense') NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `transaction_date` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`id`, `user_id`, `account_id`, `category_id`, `transaction_type`, `amount`, `description`, `transaction_date`, `created_at`) VALUES
(1, 1, 1, 9, 'expense', '2.00', 'Bar drink', '2026-04-05', '2026-04-05 12:08:22'),
(2, 1, 1, 6, 'expense', '8.00', 'Netflix', '2026-04-04', '2026-04-05 12:08:22'),
(3, 1, 3, 4, 'expense', '16.00', 'Lunch', '2026-04-04', '2026-04-05 12:08:22'),
(4, 1, 3, 5, 'expense', '50.00', 'Pet food & supplies', '2026-04-03', '2026-04-05 12:08:22'),
(5, 1, 2, 1, 'income', '1452.00', 'Monthly salary', '2026-03-01', '2026-04-05 12:08:22'),
(6, 1, 1, 7, 'expense', '30.00', 'Bus pass', '2026-03-15', '2026-04-05 12:08:22'),
(7, 1, 3, 3, 'expense', '45.00', 'Groceries', '2026-03-20', '2026-04-05 12:08:22'),
(8, 1, 2, 2, 'income', '12344.00', '', '2026-04-05', '2026-04-05 12:24:32'),
(9, 1, 2, 9, 'expense', '500.00', '', '2026-04-05', '2026-04-05 12:24:44'),
(10, 1, 3, 9, 'expense', '23.00', '', '2026-04-06', '2026-04-05 12:25:56'),
(11, 1, 2, 2, 'income', '12.00', '', '2026-04-05', '2026-04-05 12:28:13'),
(12, 1, 2, 2, 'income', '12.00', '', '2026-04-05', '2026-04-05 12:28:14'),
(13, 1, 2, 9, 'expense', '2.00', '', '2026-04-05', '2026-04-05 12:28:27'),
(14, 1, 2, 2, 'income', '3.00', '', '2026-04-05', '2026-04-05 12:29:01'),
(15, 1, 2, 4, 'expense', '3.00', '', '2026-04-05', '2026-04-05 12:29:27'),
(16, 1, 2, 5, 'expense', '13000.00', '', '2026-04-05', '2026-04-05 12:30:16'),
(17, 1, 2, 9, 'expense', '12000.00', '', '2026-04-05', '2026-04-05 12:31:25'),
(18, 1, 2, 8, 'expense', '5.00', '', '2026-04-05', '2026-04-05 12:32:03'),
(19, 1, 2, 2, 'income', '10.00', '', '2026-04-10', '2026-04-05 13:04:57'),
(24, 1, 2, 5, 'expense', '25000.00', '', '2026-04-10', '2026-04-10 02:53:46'),
(25, 3, 5, 18, 'income', '200000.00', 'Salary', '2026-04-10', '2026-04-10 03:40:01'),
(26, 3, 5, 13, 'expense', '10000.00', 'food', '2026-04-10', '2026-04-10 03:40:39'),
(27, 3, 5, 15, 'expense', '2000.00', '', '2026-04-03', '2026-04-10 03:41:38');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `gender` varchar(10) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `email`, `password`, `full_name`, `created_at`, `gender`, `date_of_birth`) VALUES
(1, 'demo', 'demo@example.com', 'demo123', 'Demo User', '2026-04-05 12:08:21', NULL, NULL),
(2, 'bhavika', 'user@bhavi.com', 'bhavi123', 'Bhavika Dhamecha', '2026-04-09 18:53:05', 'Female', '2007-02-14'),
(3, 'ripatel', '250160450045.gvp@gujaratvidyapith.org', '456', 'Riya patel', '2026-04-10 03:14:19', 'Female', '2000-04-05');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `accounts`
--
ALTER TABLE `accounts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `budgets`
--
ALTER TABLE `budgets`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `transactions`
--
ALTER TABLE `transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `account_id` (`account_id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `accounts`
--
ALTER TABLE `accounts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `budgets`
--
ALTER TABLE `budgets`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `accounts`
--
ALTER TABLE `accounts`
  ADD CONSTRAINT `accounts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `budgets`
--
ALTER TABLE `budgets`
  ADD CONSTRAINT `budgets_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `budgets_ibfk_2` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `categories_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `transactions`
--
ALTER TABLE `transactions`
  ADD CONSTRAINT `transactions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_ibfk_2` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_ibfk_3` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
