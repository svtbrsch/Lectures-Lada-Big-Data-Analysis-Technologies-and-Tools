-- Базовый UPDATE

UPDATE products
SET price = 90,
	stock_quanity = 25,
	is_active = true
WHERE product_id = 1;

SELECT * FROM products ORDER BY product_id ASC;

UPDATE products
SET stock_quanity = 20
WHERE sku = 'ART0001';

UPDATE products
SET price = ROUND(price * 0.95, 2) -- ROUND для округления
WHERE sku = 'ART0001'
RETURNING product_id, product_name, price;

UPDATE products
SET is_active = false
WHERE sku = 'ART0001';

-- Изменение категории

SELECT * FROM products WHERE category = ' Пищевые продукты';

UPDATE products
SET category = 'Еда'
WHERE category = ' Пищевые продукты';

SELECT * FROM products WHERE category = 'Еда';

-- Подготовка к транзакциям

BEGIN;
UPDATE products SET stock_quanity = 20 WHERE sku = 'ART0001';
SELECT SELECT * FROM products;
-- COMMIT; OR ROLLBACK;

-- Мини практика UPDATE
SELECT * FROM products WHERE sku = 'ART0001';
UPDATE products SET stock_quanity = stock_quanity + 5 WHERE sku = 'ART0001';
UPDATE products SET price = ROUND(price * 0.97,2) WHERE sku = 'ART0001'
RETURNING *;