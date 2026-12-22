-- Удаление товара под айди 5
SELECT * FROM products WHERE product_id = 5;
DELETE FROM products WHERE product_id = 5
RETURNING *;

-- Удаление ВСЕХ строк, за исключением самой таблицы и её колон и ограничений
DELETE FROM products;

-- Мягкое удаление, деактивация
UPDATE products
SET is_active = false
WHERE product_id = 5;

-- Менять структуру с помощью ALTER TABLE (Например добавление колоны)
ALTER TABLE products
ADD COLUMN brand VARCHAR(80);

-- Удаление колоны
ALTER TABLE products
DROP COLUMN discount_percent;

-- Добавляем колонну с параметром DEFAULT и CHECK
ALTER TABLE products
ADD COLUMN discount_percent NUMERIC(5,2)
NOT NULL DEFAULT 0
CHECK (discount_percent BETWEEN 0 AND 100);

-- Переименование колон
ALTER TABLE products
RENAME COLUMN product_name TO name;

-- Изменение типа
ALTER TABLE products
ALTER COLUMN category TYPE TEXT;

-- Удаление колонны
ALTER TABLE products
DROP COLUMN brand;

-- Удаление таблицы
DROP TABLE products;

-- Переименование таблицы
ALTER TABLE products RENAME to products_demo;

-- DELETE по условию
SELECT * FROM products WHERE category = 'Тестовые';
DELETE FROM products WHERE 	category = 'Тестовые';

-- Мини практика
ALTER TABLE products ADD COLUMN supplier VARCHAR(100);
UPDATE products SET supplier = 'Поставщик 1'
WHERE product_id IN (1,2);
ALTER TABLE products
RENAME COLUMN supplier TO supplier_name;
