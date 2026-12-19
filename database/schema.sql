CREATE DATABASE dompetku_V2 ;

USE dompetku_V2 ;

-- 1. Tabel pengguna
CREATE TABLE IF NOT EXISTS users (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Tabel kategori (user_id NULL = kategori bawaan sistem)
CREATE TABLE IF NOT EXISTS categories (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NULL,
  name VARCHAR(50) NOT NULL,
  type ENUM('income', 'expense') NOT NULL,
  icon VARCHAR(50) DEFAULT 'tag',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_categories_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3. Tabel transaksi
CREATE TABLE IF NOT EXISTS transactions (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  category_id INT UNSIGNED NOT NULL,
  amount BIGINT UNSIGNED NOT NULL,
  type ENUM('income', 'expense') NOT NULL,
  note VARCHAR(150) NULL,
  tx_date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_transactions_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_transactions_category
    FOREIGN KEY (category_id) REFERENCES categories(id)
    ON DELETE RESTRICT,
  INDEX idx_transactions_user_date (user_id, tx_date),
  INDEX idx_transactions_category (category_id)
) ENGINE=InnoDB;

-- 4. Tabel batas anggaran mingguan per kategori
CREATE TABLE IF NOT EXISTS weekly_budgets (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id INT UNSIGNED NOT NULL,
  category_id INT UNSIGNED NOT NULL,
  limit_amount BIGINT UNSIGNED NOT NULL,
  week_start_date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_budgets_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_budgets_category
    FOREIGN KEY (category_id) REFERENCES categories(id)
    ON DELETE CASCADE,
  UNIQUE KEY uq_user_cat_week (user_id, category_id, week_start_date)
) ENGINE=InnoDB;

USE dompetku_v2;

INSERT INTO categories (user_id, name, type, icon) VALUES
  (NULL, 'Makan & Minum',  'expense', 'utensils'),
  (NULL, 'Kos & Tagihan',  'expense', 'home'),
  (NULL, 'Transport',      'expense', 'bus'),
  (NULL, 'Tugas & Kuliah', 'expense', 'book'),
  (NULL, 'Hiburan',        'expense', 'gamepad'),
  (NULL, 'Lainnya',        'expense', 'tag'),
  (NULL, 'Uang Saku',      'income',  'wallet'),
  (NULL, 'Beasiswa',       'income',  'award'),
  (NULL, 'Freelance',      'income',  'briefcase');

USE dompetku_v2;

-- CREATE
INSERT INTO users (name, email, password_hash)
VALUES ('Muhammad Mahlayan', 'mahlayan@example.com', '$2y$10$contohHashBcryptSajaUntukTes');

INSERT INTO transactions (user_id, category_id, amount, type, note, tx_date)
VALUES (1, 7, 1500000, 'income', 'Uang saku bulanan', CURDATE());

INSERT INTO transactions (user_id, category_id, amount, type, note, tx_date)
VALUES (1, 1, 18000, 'expense', 'Nasi padang kantin', CURDATE());

INSERT INTO weekly_budgets (user_id, category_id, limit_amount, week_start_date)
VALUES (1, 1, 150000, '2026-12-14');

-- READ (Riwayat transaksi + kategori)
SELECT
  t.id,
  t.tx_date,
  c.name AS category,
  t.type,
  t.amount,
  t.note
FROM transactions t
JOIN categories c ON t.category_id = c.id
WHERE t.user_id = 1
ORDER BY t.tx_date DESC, t.id DESC;

-- READ (Ringkasan saldo)
SELECT
  COALESCE(SUM(CASE WHEN type = 'income'  THEN amount ELSE 0 END), 0) AS total_income,
  COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0) AS total_expense,
  COALESCE(SUM(CASE WHEN type = 'income'  THEN amount ELSE -amount END), 0) AS balance
FROM transactions
WHERE user_id = 1;

-- READ (Pemakaian anggaran mingguan)
SELECT
  c.name AS category,
  wb.limit_amount,
  COALESCE(SUM(t.amount), 0) AS spent,
  ROUND((COALESCE(SUM(t.amount), 0) / wb.limit_amount) * 100, 1) AS used_percent
FROM weekly_budgets wb
JOIN categories c ON wb.category_id = c.id
LEFT JOIN transactions t
  ON t.user_id = wb.user_id
  AND t.category_id = wb.category_id
  AND t.type = 'expense'
  AND t.tx_date BETWEEN wb.week_start_date AND DATE_ADD(wb.week_start_date, INTERVAL 6 DAY)
WHERE wb.user_id = 1
GROUP BY wb.id, c.name, wb.limit_amount;

-- UPDATE
UPDATE transactions
SET amount = 20000,
    note = 'Nasi padang + es teh'
WHERE id = 2
  AND user_id = 1;

UPDATE weekly_budgets
SET limit_amount = 175000
WHERE user_id = 1
  AND category_id = 1
  AND week_start_date = '2026-12-14';

-- DELETE
DELETE FROM transactions
WHERE id = 2
  AND user_id = 1;