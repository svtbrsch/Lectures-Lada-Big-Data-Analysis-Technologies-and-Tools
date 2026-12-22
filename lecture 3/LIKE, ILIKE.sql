-- IN позволяет показать хотя бы 1 подходящий вариант из возможных, т.е компактный OR
SELECT *
FROM products
WHERE category IN ('Еда', ' Товары для дома')
ORDER BY sku ASC;

-- NOT IN
SELECT *
FROM products
WHERE category NOT IN (' Товары для дома')
ORDER BY sku ASC;

-- IN для ID
SELECT *
FROM products
WHERE product_id IN (1,3,5)
ORDER BY sku ASC;

-- IN и WHERE
SELECT *
FROM products
WHERE category IN ('Еда', ' Товары для дома')
	AND price < 300
ORDER BY sku ASC;

-- IN и активность
SELECT *
FROM products
WHERE category IN ('Еда', ' Товары для дома')
	AND is_active = true
ORDER BY sku ASC;

-- LIKE поиск
SELECT *
FROM products
WHERE product_name LIKE '%Торт%';

-- Подчёркиание
SELECT sku
FROM products
WHERE sku LIKE 'ART000_'
ORDER BY sku ASC;

-- ILIKE, позволяет испоть как ЗАГЛАВНЫЕ так и маленькие буквы
SELECT product_name
FROM products
WHERE product_name ILIKE '%ечка%'
ORDER BY sku ASC;

-- LIKE по sku
SELECT sku, product_name
FROM products
WHERE sku LIKE 'ART000%'
ORDER BY sku ASC;

-- LIKE и цена 
SELECT product_name, price
FROM products
WHERE product_name ILIKE '%ТЮГ%'
ORDER BY sku ASC;

--