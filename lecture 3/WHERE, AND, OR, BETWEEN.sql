-- WHERE как фильтр
SELECT product_name, category, price
FROM products
WHERE price > 10000;

-- Равенство
SELECT *
FROM products
WHERE category = 'Еда';

-- Все, кроме
SELECT * 
FROM products 
WHERE category <> 'Еда';

-- Сравнение чисел
SELECT product_name, price
FROM products 
WHERE price >= 5000;

-- Диапазон BETWEEN
SELECT product_name, price 
FROM products 
WHERE price BETWEEN 3000 AND 10000;

-- NOT BETWEEN
SELECT product_name, price
FROM products 
WHERE price NOT BETWEEN 3000 AND 10000;

--AND
SELECT * 
FROM products 
WHERE category = 'Еда' 
	AND price < 5000;

-- OR
SELECT * 
FROM products 
WHERE category = 'Еда' 
	OR category = ' Товары для дома';

-- Скобки
SELECT * 
FROM products 
WHERE is_active = true 
	AND (category = 'Еда' 
	OR category = ' Товары для дома');

-- BOOLEAN
SELECT product_name, is_active 
FROM products 
WHERE is_active = true;

-- Дата
SELECT product_name, created_at 
FROM products
WHERE created_at >= '2026-09-01';

-- Проверяем результат
SELECT COUNT(*) 
FROM products 
WHERE price BETWEEN 1000 AND 3000;

-- Условие по остатку
SELECT product_name, stock_quanity 
FROM products
WHERE stock_quanity <= 10;

-- Несколько критериев
SELECT product_name, stock_quanity, category, price 
FROM products
WHERE is_active = true
	AND price >= 300
	AND stock_quanity > 0;

-- Проверка по шагам
SELECT COUNT(*)
FROM products 
WHERE is_active = true;

SELECT COUNT(*)
FROM products 
WHERE is_active = true 
	AND price >= 300;

SELECT COUNT(*) 
FROM products 
WHERE is_active = true 
	AND price >= 300
	AND stock_quanity > 0;

-- Практика
SELECT product_name, category, price
FROM products
WHERE category = 'Еда'
	AND (price BETWEEN 20 AND 500)
	AND is_active = true;

-- Условие по несколльким диапазонам
SELECT product_name, category, price
FROM products
WHERE (price BETWEEN 20 AND 100)
	OR (price BETWEEN 400 AND 5000);

-- Активность и остаток
SELECT * 
FROM products 
WHERE is_active = true 
	AND stock_quanity >0;

-- Дата как диапазон
SELECT * 
FROM products
WHERE (created_at BETWEEN '2026-09-01' AND '2026-12-31 23:59:59');

-- Проверка отрицательного результата
SELECT COUNT(*)
FROM products
WHERE price < 0;

-- MIN / MAX
SELECT MIN(price), MAX(price)
FROM products;

-- Финальная практика WHERE
SELECT product_name, category, price, stock_quanity
FROM products
WHERE is_active = true
	AND (category = 'Еда' OR category = ' Товары для дома')
	AND (price BETWEEN 20 AND 100)
	AND stock_quanity > 0;