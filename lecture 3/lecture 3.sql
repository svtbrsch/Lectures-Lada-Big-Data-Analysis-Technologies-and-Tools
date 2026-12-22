SELECT * 
FROM products
ORDER BY sku ASC;

-- Практическая работа

-- Создание таблицы и её заполнение выполненно в файле lecture 2 далее продолжаем работу с ней
-- (1-3). Добавим в таблицу products  ещё товаров до общего их количества равного 30, 2 товара из них с категорией NULL, с помощью массового INSERT
INSERT INTO products (sku, category, brand, product_name, price, stock_quantity) 
	VALUES
	('ART0013', 'Техника', 'Электро', 'Наушники', 50.00, 57),
	('ART0014', 'Пищевые продукты', 'Селянкин', 'Тушёнка', 179.99, 19),
	('ART0015', 'Товары для дома', 'Домодедов', 'Швабра', 300.00, 45),
	('ART0016', 'Одежда', 'Тепло рядом', 'Носки', 20.00, 247),
	('ART0017', 'Техника', 'Электро', 'Эл. дрель', 3940.00, 2),
	('ART0018', 'Одежда', 'Холодяево', 'Тапочки', 110.00, 7),
	('ART0019', 'Техника', 'Техноторг', 'Зарядка', 650.00, 16),
	('ART0020', 'Товары для дома', 'Домодедов', 'Ведро', 70.00, 4),
	('ART0021', NULL, 'Вкусняшкино', 'Кетчуп', 89.99, 59),
	('ART0022', 'Пищевые продукты', 'Селянкин', 'Огурцы маринованные', 399.00, 30),
	('ART0023', 'Товары для дома', 'Домодедов', 'Пепельница', 65.99, 5),
	('ART0024', 'Техника', 'Электро', 'Компьютерная мышь', 278.00, 11),
	('ART0025', 'Одежда', 'Тепло рядом', 'Кольца', 21.00, 147),
	('ART0026', NULL, 'Тепло рядом', 'Майки', 510.00, 21),
	('ART0027', 'Сладости', 'Сладкоежка', 'Шоколадная плитка', 140.00, 63),
	('ART0028', 'Сладости', 'Селянкин', 'Печенья', 187.99, 18),
	('ART0029', 'Техника', 'Электро', 'Клавиатура', 449.99, 14),
	('ART0030', 'Сладости', 'Вкусняшкино', 'Вафли', 199.99, 45)
RETURNING *;


-- (4-5). 12 SELECT
-- 1. WHERE по цене и остатку - товары дороже 100 и с остатком больше 20
SELECT product_id, product_name, category, price, stock_quantity
FROM products
WHERE price > 100 AND stock_quantity > 20;

-- 2. BETWEEN с включёнными границами - цены от 100 до 200 включительно
SELECT product_id, product_name, price
FROM products
WHERE price BETWEEN 100.00 AND 200.00;

-- 3. IN по трём категориям
SELECT product_id, product_name, category, price
FROM products
WHERE category IN ('Техника', 'Сладости', 'Одежда');

-- 4. LIKE - названия, начинающиеся на 'К' (регистр важен)
SELECT product_id, product_name, category
FROM products
WHERE product_name LIKE 'К%';

-- 5. ILIKE - то же условие, но без учёта регистра
SELECT product_id, product_name, category
FROM products
WHERE product_name ILIKE '%а';

-- 6. IS NULL / IS NOT NULL
-- товары без категории
SELECT product_id, product_name, category, price
FROM products
WHERE category IS NULL;

-- товары с заполненной категорией и активные
SELECT product_id, product_name, category, is_active
FROM products
WHERE category IS NOT NULL AND is_active = true;

-- 7. AND + OR со скобками
SELECT product_id, product_name, category, price, stock_quantity
FROM products
WHERE (category = 'Техника' OR category = 'Сладости')
  AND price > 150
  AND stock_quantity > 10;

-- 8. ORDER BY по двум полям - категория по алфавиту, внутри неё - цена по убыванию
SELECT product_id, product_name, category, price
FROM products
WHERE category IS NOT NULL
ORDER BY category ASC, price DESC;

-- 9. Топ-5 через ORDER BY + LIMIT - пять самых дорогих товаров
SELECT product_id, product_name, price
FROM products
ORDER BY price DESC
LIMIT 5;

-- 10. Вторая страница через LIMIT + OFFSET - при размере страницы 10 это строки 11–20 (OFFSET пропускает первые десять)
SELECT product_id, product_name, category, price
FROM products
WHERE category IS NOT NULL
ORDER BY product_id
LIMIT 10 OFFSET 10;

-- 11. Комбинированный поиск по шаблону с фильтрами - продукты питания дешевле 200 с остатком, привязанным к скидке
SELECT product_id, product_name, category, price, stock_quantity, discount_percent
FROM products
WHERE category = 'Пищевые продукты'
  AND (price < 200 OR discount_percent > 0)
  AND product_name ILIKE '%е%'
ORDER BY price, stock_quantity DESC
LIMIT 10;

-- 12. Агрегирующий выбор с сортировкой по вычисляемому полю - потенциальная выручка по остатку, топ-7
SELECT product_id, product_name, category, price, stock_quantity,
	   price * stock_quantity AS potential_revenue -- вычисляемое (производное) поле - это колонка, которой нет в таблице, а вычисляется прямо в момент выборки
FROM products
WHERE is_active = true
  AND price BETWEEN 20.00 AND 4000.00
ORDER BY potential_revenue DESC, product_name ASC
LIMIT 7;


-- Итоговый запрос
-- В каких товарах из категорий "Техника", "Одежда" и "Сладости"
-- в среднем ценовом сегменте (от 100 до 2000 р) с большим остатком (от 100 штук)
-- сейчас "заморожено" больше всего денег? Покажите топ-5 по потенциальной выручке
SELECT product_name, -- SELECT выбираем нужные столбцы для решения нашей задачи
       category,
       price,
       stock_quantity,
       price * stock_quantity AS potential_revenue -- вычисляемое (производное) поле - это колонка, которой нет в таблице, а вычисляется прямо в момент выборки
FROM products -- Выбираем из какой таблицы берём данные столбцов и строк
WHERE price BETWEEN 100.00 AND 2000.00 -- Где цена между ровно или больше 100 и меньше или равно 2000
  AND (category = 'Техника' OR category = 'Одежда' OR category = 'Сладости') -- И так же категория техника или одежда или сладости
  AND stock_quantity >= 10 -- И остаток больше или равен 10
ORDER BY potential_revenue DESC, product_name ASC -- Сортируем по созданному для селекта стобцу по убыванию И по наименованию продукта по алфавиту, во избежание ошибок вывода при одинаковых выручках
LIMIT 5; -- Максимум вывод 5 строк, топ -5

-- Ожидаемый результат: 
-- 1. Дешёвая мелочёвка отпадёт по цене: 'Носки' (20 р) и 'Кольца' (21 р) не входят в диапазон 100–2000, хотя остатков у них много
-- 2. 'Тапочки' (110 р, 'Одежда') проходят по цене и категории, но вылетают по остатку — их всего 7 штук
-- 3. Товары с NULL в категории ('Кетчуп', 'Майки') тоже отпадают — сравнение с NULL даёт не истину
-- 4. Ожидаю выше всего 'Зарядку', максимум 5 строк, скорее всего их по фильтру больше, но последующие отрежет LIMIT 5

-- Отдельно отметить запрос, который дал неожиданный результат, и объяснить почему
-- Запрос к SELECT #3 с IN

-- Ожидание: в таблице 10 товаров из категорий техника, сладости, одежда
-- Наушники, Эл. дрель, Зарядка, Клавиатура, Носки, Тапочки, Кольца, Шоколадная плитка, Печенье, Вафли.
-- Значит, должно вернуться 10 строк.

-- Результат: строк только 9. Товары Кетчуп и Майки ведут себя странно:
-- у маек и кетчупа категория [null], и они словно исчезают из выборки, хотя формально не из категорий Техника, Сладости и Одежда - а в списке их как раз нет.

-- Причина: трёхзначная логика SQL. Кроме истины и лжи в нём есть третье значение - UNKNOWN (неизвестно), и оно появляется при любом сравнении с NULL.