PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS v_tools_screen;
DROP TABLE IF EXISTS rentals;
DROP TABLE IF EXISTS tools;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS categories;
CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE clients (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    phone TEXT
);

CREATE TABLE tools (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT NOT NULL REFERENCES categories(name),
    price_per_day REAL NOT NULL CONSTRAINT chk_tools_price
        CHECK (typeof(price_per_day) IN ('integer', 'real') AND price_per_day > 0)
);

CREATE TABLE rentals (
    id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(id),
    tool_id INTEGER NOT NULL REFERENCES tools(id),
    rent_date TEXT NOT NULL,
    return_date TEXT,
    deposit REAL NOT NULL CONSTRAINT chk_rentals_deposit
        CHECK (typeof(deposit) IN ('integer', 'real') AND deposit >= 0)
);

CREATE INDEX idx_tools_category ON tools(category);
CREATE INDEX idx_rentals_client ON rentals(client_id);
CREATE INDEX idx_rentals_tool ON rentals(tool_id);

CREATE VIEW v_tools_screen AS
SELECT t.id AS "ID",
       t.name AS "Инструмент",
       c.name AS "Категория",
       t.price_per_day AS "Цена за день"
FROM tools AS t
JOIN categories AS c ON c.name = t.category;
INSERT INTO categories (id, name) VALUES
    (1, 'Ручной инструмент'),
    (2, 'Электроинструмент');

INSERT INTO clients (id, name, phone) VALUES
    (1, 'Абрамов Пётр', '111'),
    (2, 'Ковалёва Мария', NULL),
    (3, 'Смирнов Игорь', '333');

INSERT INTO tools (id, name, category, price_per_day) VALUES
    (1, 'Дрель ударная', 'Электроинструмент', 150),
    (2, 'Молоток', 'Ручной инструмент', 60),
    (3, 'Шуруповёрт', 'Электроинструмент', 120),
    (4, 'Пила', 'Ручной инструмент', 80),
    (5, 'Перфоратор', 'Электроинструмент', 250),
    (6, 'Гаечный ключ ПР18', 'Ручной инструмент', 90);

INSERT INTO rentals (id, client_id, tool_id, rent_date, return_date, deposit) VALUES
    (1, 1, 1, '2026-11-02', '2026-11-05', 500),
    (2, 2, 3, '2026-11-03', NULL, 400),
    (3, 3, 2, '2026-11-04', '2026-11-06', 100),
    (4, 1, 5, '2026-11-06', NULL, 800),
    (5, 2, 4, '2026-11-07', '2026-11-09', 150);
PRAGMA foreign_keys;

SELECT 'categories' AS "Таблица", COUNT(*) AS "Строк" FROM categories
UNION ALL SELECT 'clients', COUNT(*) FROM clients
UNION ALL SELECT 'tools', COUNT(*) FROM tools
UNION ALL SELECT 'rentals', COUNT(*) FROM rentals;

SELECT COUNT(*) AS "На руках" FROM rentals WHERE return_date IS NULL;

SELECT SUM(price_per_day) AS "Сумма цен" FROM tools;
SELECT SUM(deposit) AS "Сумма залогов" FROM rentals;

PRAGMA foreign_key_check;

SELECT COUNT(*) AS "Выдачи без клиента"
FROM rentals AS r LEFT JOIN clients AS c ON r.client_id = c.id
WHERE c.id IS NULL;

SELECT COUNT(*) AS "Выдачи без инструмента"
FROM rentals AS r LEFT JOIN tools AS t ON r.tool_id = t.id
WHERE t.id IS NULL;

SELECT COUNT(*) AS "Инструменты без категории"
FROM tools AS t LEFT JOIN categories AS c ON t.category = c.name
WHERE c.name IS NULL;

SELECT c.name AS "Клиент", t.name AS "Инструмент", r.rent_date AS "Дата выдачи"
FROM rentals AS r
JOIN clients AS c ON c.id = r.client_id
JOIN tools AS t ON t.id = r.tool_id
ORDER BY r.id
LIMIT 2;

SELECT * FROM v_tools_screen ORDER BY "Цена за день" DESC, "ID";
