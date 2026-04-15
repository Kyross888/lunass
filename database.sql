-- ============================================================
--  Luna's Ilonggo Legacy POS — Full Database
--  Matches: auth.php, orders.php, products.php, customers.php
-- ============================================================
SET FOREIGN_KEY_CHECKS = 0;
SET time_zone = "+08:00";

CREATE DATABASE IF NOT EXISTS `pos_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `pos_db`;

-- ── branches ─────────────────────────────────────────────────
CREATE TABLE `branches` (
  `id`         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name`       VARCHAR(120) NOT NULL,
  `address`    VARCHAR(255) DEFAULT NULL,
  `contact`    VARCHAR(30)  DEFAULT NULL,
  `is_active`  TINYINT(1)   NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── users ────────────────────────────────────────────────────
CREATE TABLE `users` (
  `id`          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `branch_id`   INT UNSIGNED DEFAULT NULL,
  `first_name`  VARCHAR(80)  NOT NULL,
  `last_name`   VARCHAR(80)  NOT NULL,
  `email`       VARCHAR(180) NOT NULL UNIQUE,
  `password`    VARCHAR(255) NOT NULL,
  `role`        ENUM('admin','cashier','staff') NOT NULL DEFAULT 'staff',
  `employee_id` VARCHAR(30)  DEFAULT NULL,
  `phone`       VARCHAR(20)  DEFAULT NULL,
  `is_active`   TINYINT(1)   NOT NULL DEFAULT 1,
  `created_at`  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`branch_id`) REFERENCES `branches`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── products ─────────────────────────────────────────────────
CREATE TABLE `products` (
  `id`          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `branch_id`   INT UNSIGNED  DEFAULT NULL,
  `name`        VARCHAR(150)  NOT NULL,
  `category`    VARCHAR(80)   NOT NULL DEFAULT 'Uncategorized',
  `price`       DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `stock`       INT           NOT NULL DEFAULT 0,
  `image_path`  VARCHAR(255)  DEFAULT NULL,
  `icon`        VARCHAR(80)   DEFAULT NULL,
  `is_active`   TINYINT(1)    NOT NULL DEFAULT 1,
  `created_at`  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at`  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── customers ────────────────────────────────────────────────
CREATE TABLE `customers` (
  `id`          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `branch_id`   INT UNSIGNED  DEFAULT NULL,
  `name`        VARCHAR(120)  NOT NULL,
  `email`       VARCHAR(180)  DEFAULT NULL,
  `phone`       VARCHAR(20)   DEFAULT NULL,
  `address`     TEXT          DEFAULT NULL,
  `visits`      INT UNSIGNED  NOT NULL DEFAULT 0,
  `total_spent` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  `last_visit`  DATE          DEFAULT NULL,
  `created_at`  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`branch_id`) REFERENCES `branches`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── transactions ─────────────────────────────────────────────
CREATE TABLE `transactions` (
  `id`              INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `reference_no`    VARCHAR(20)   NOT NULL UNIQUE,
  `branch_id`       INT UNSIGNED  DEFAULT NULL,
  `user_id`         INT UNSIGNED  DEFAULT NULL,
  `customer_id`     INT UNSIGNED  DEFAULT NULL,
  `order_type`      ENUM('Dine-in','Take-out','Delivery') NOT NULL DEFAULT 'Dine-in',
  `payment_method`  ENUM('Cash','GCash','Card','Coupon')  NOT NULL DEFAULT 'Cash',
  `subtotal`        DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `discount`        DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `coupon_discount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `total`           DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `status`          ENUM('completed','voided','pending') NOT NULL DEFAULT 'completed',
  `created_at`      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_created_at` (`created_at`),
  FOREIGN KEY (`branch_id`)   REFERENCES `branches`(`id`)   ON DELETE SET NULL,
  FOREIGN KEY (`user_id`)     REFERENCES `users`(`id`)      ON DELETE SET NULL,
  FOREIGN KEY (`customer_id`) REFERENCES `customers`(`id`)  ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── transaction_items ────────────────────────────────────────
CREATE TABLE `transaction_items` (
  `id`             INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `transaction_id` INT UNSIGNED  NOT NULL,
  `product_id`     INT UNSIGNED  DEFAULT NULL,
  `product_name`   VARCHAR(150)  NOT NULL,
  `unit_price`     DECIMAL(10,2) NOT NULL,
  `quantity`       INT UNSIGNED  NOT NULL DEFAULT 1,
  `line_total`     DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`transaction_id`) REFERENCES `transactions`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`product_id`)     REFERENCES `products`(`id`)     ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── coupons ──────────────────────────────────────────────────
CREATE TABLE `coupons` (
  `id`              INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  `code`            VARCHAR(30)   NOT NULL UNIQUE,
  `discount_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `discount_type`   ENUM('fixed','percent') NOT NULL DEFAULT 'fixed',
  `is_active`       TINYINT(1)    NOT NULL DEFAULT 1,
  `expires_at`      DATE          DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── password_resets ──────────────────────────────────────────
CREATE TABLE `password_resets` (
  `id`         INT AUTO_INCREMENT PRIMARY KEY,
  `user_id`    INT NOT NULL,
  `code`       VARCHAR(6)  NOT NULL,
  `token`      VARCHAR(64) DEFAULT NULL,
  `expires_at` DATETIME    NOT NULL,
  `used`       TINYINT(1)  DEFAULT 0,
  `created_at` TIMESTAMP   DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── SEED DATA ─────────────────────────────────────────────────

INSERT INTO `branches` (`id`,`name`,`address`,`contact`) VALUES
(1, 'Festive Walk',    'Festive Walk, Iloilo City',          '+63 33 123 0001'),
(2, 'SM City Central', 'SM City, Central Iloilo',            '+63 33 123 0002'),
(3, 'General Luna',    '123 General Luna St., Iloilo City',  '+63 33 123 0003'),
(4, 'Jaro',            'Jaro District, Iloilo City',         '+63 33 123 0004'),
(5, 'Molo',            'Molo District, Iloilo City',         '+63 33 123 0005'),
(6, 'La Paz',          'La Paz, Iloilo City',                '+63 33 123 0006'),
(7, 'Calumpang',       'Calumpang, Iloilo City',             '+63 33 123 0007'),
(8, 'Tagbak',          'Tagbak, Jaro, Iloilo City',          '+63 33 123 0008');

-- password = "password" (bcrypt)
INSERT INTO `users` (`branch_id`,`first_name`,`last_name`,`email`,`password`,`role`) VALUES
(1, 'Admin',   'User',    'admin@lunas.com',   '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin'),
(3, 'Cashier', 'One',     'cashier@lunas.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'cashier');

INSERT INTO `coupons` (`code`,`discount_amount`,`discount_type`) VALUES
('SAVE500', 500.00, 'fixed'),
('DISC10',   10.00, 'percent');

-- Products
INSERT INTO `products` (`name`,`category`,`price`,`stock`,`image_path`) VALUES
('Tocino','Breakfast',129,50,'img/6626932.webp'),
('Spam','Breakfast',142,50,'img/6626929.webp'),
('Bacon','Breakfast',129,50,'img/8160046.webp'),
('Hungarian Sausage','Breakfast',142,50,'img/6626931.webp'),
('Tapa','Breakfast',129,50,'img/6626928.webp'),
('Burger Steak','Breakfast',91,50,'img/13552550.webp'),
('Tapsilog','Breakfast',170,50,'img/17233968.webp'),
('Tocilog','Breakfast',145,50,'img/5380943.webp'),
('Longsilog','Breakfast',145,50,'img/17233961.webp'),
('Cornsilog','Breakfast',145,50,'img/17233959.webp'),
('Embosilog','Breakfast',145,50,'img/17233963.webp'),
('Porksilog','Breakfast',180,50,'img/17233962.webp'),
('Hotsilog','Breakfast',145,50,'img/17233960.webp'),
('Spamsilog','Breakfast',175,50,'img/17233964.webp'),
('Hamsilog','Breakfast',145,50,'img/37233529.webp'),
('Bangsilog','Breakfast',180,50,'img/17233965.webp'),
('Hungsilog','Breakfast',230,50,'img/41915584.webp'),
('Longganisa','Breakfast',116,50,NULL),
('La Paz Batchoy','Merienda',140,50,'img/17233972.webp'),
('Special Batchoy','Merienda',160,50,'img/17233972.webp'),
('Lomi','Merienda',150,50,'img/5380962.webp'),
('Bihon Guisado','Merienda',150,50,'img/17233969.webp'),
('Sotanghon Guisado','Merienda',170,50,'img/37233252.webp'),
('Pancit Molo','Merienda',120,50,NULL),
('Classic Burger','Burgers And Sandwiches',49,50,'img/11314900.webp'),
('Cheese Burger','Burgers And Sandwiches',66,50,'img/11466934.webp'),
('Egg CheeseBurger','Burgers And Sandwiches',79,50,NULL),
('Bacon CheeseBurger','Burgers And Sandwiches',97,50,NULL),
('DBL Cheese Burger','Burgers And Sandwiches',111,50,NULL),
('Tuna Sandwich (Doubles)','Burgers And Sandwiches',128,50,NULL),
('SPAM, Cheese, And Egg','Burgers And Sandwiches',84,50,NULL),
('Ham, Cheese & Egg Sandwich W/ Fries','Burgers And Sandwiches',95,50,NULL),
('Ham & Cheese Sandwich With Fries','Burgers And Sandwiches',80,50,NULL),
('Spam & Egg Sandwich With Fries','Burgers And Sandwiches',120,50,NULL),
('Burger With Fries','Burgers And Sandwiches',100,50,NULL),
('Cheeseburger With Fries','Burgers And Sandwiches',110,50,NULL),
('Bacon Cheeseburger With Fries','Burgers And Sandwiches',125,50,NULL),
('Nachos','Burgers And Sandwiches',120,50,NULL),
('Meaty Hotdog Bunwich','Burgers And Sandwiches',120,50,NULL),
('Roasted Chicken','Rice Meal',190,50,NULL),
('Crispy Pork Belly','Rice Meal',200,50,NULL),
('2pcs Honey Sriracha','Rice Meal',125,50,NULL),
('4pcs Honey Sriracha','Rice Meal',200,50,NULL),
('2pcs Garlic Parmesan','Rice Meal',125,50,'img/32770604.webp'),
('4 pcs Garlic Parmesan','Rice Meal',200,50,'img/32770604.webp'),
('2pcs Teriyaki','Rice Meal',125,50,'img/32770492.webp'),
('4pcs Teriyaki','Rice Meal',200,50,'img/32770492.webp'),
('2pcs Buffalo','Rice Meal',125,50,'img/32770496.webp'),
('4 pcs Buffalo','Rice Meal',200,50,'img/32770496.webp'),
('Garlic Beef Broccoli','Rice Meal',129,50,'img/13811640.webp'),
('Chicken Ala King','Rice Meal',129,50,'img/13954807.webp'),
('2 pcs Salted Egg','Rice Meal',125,50,NULL),
('4 pcs Salted Egg','Rice Meal',125,50,NULL),
('Egg Arrozcaldo','Native',75,50,'img/5380781.webp'),
('Native Chicken Arrozcaldo','Native',100,50,'img/5380783.webp'),
('Native Chicken & Egg','Native',110,50,NULL),
('Atay Baticolon','Native',85,50,NULL),
('Native Chicken Bits','Native',95,50,NULL),
('Arrozcaldo Plain','Native',60,50,NULL),
('Leche Flan','Dessert',160,30,'img/17233978.webp'),
('Leche Flan (Small)','Dessert',60,30,'img/17233981.webp'),
('Tapioca (Buko Pandan)','Dessert',60,30,'img/17233979.webp'),
('Black Sambo (Small)','Dessert',60,30,'img/17233980.webp'),
('Halo-Halo','Dessert',95,30,NULL),
('Iced Tea','Drinks',35,100,NULL);

-- Sample transactions
INSERT INTO `transactions` (`reference_no`,`branch_id`,`user_id`,`order_type`,`payment_method`,`subtotal`,`total`,`status`,`created_at`) VALUES
('LUNA-4020',3,2,'Dine-in','Cash',850,850,'completed','2026-02-22 09:15:00'),
('LUNA-4021',3,2,'Take-out','Cash',120,120,'completed','2026-02-22 11:20:00'),
('LUNA-4022',3,2,'Dine-in','Cash',470.40,470.40,'completed','2026-02-22 12:45:00');

INSERT INTO `transaction_items` (`transaction_id`,`product_id`,`product_name`,`unit_price`,`quantity`,`line_total`) VALUES
(1,7,'Tapsilog',170,2,340),(1,19,'La Paz Batchoy',140,2,280),(1,59,'Leche Flan',160,1,160),(1,63,'Iced Tea',35,2,70),
(2,20,'Special Batchoy',120,1,120),
(3,19,'La Paz Batchoy',140,2,280),(3,1,'Tocino',129,1,129),(3,63,'Iced Tea',35,2,70);

SET FOREIGN_KEY_CHECKS = 1;
