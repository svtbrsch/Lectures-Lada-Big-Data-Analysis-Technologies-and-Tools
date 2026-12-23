-- (1-2). Создаём orders и order_items
CREATE TABLE orders (
    order_id    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status      VARCHAR(30) NOT NULL DEFAULT 'new',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id      BIGINT NOT NULL REFERENCES orders(order_id),
    product_id    BIGINT NOT NULL REFERENCES products(product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0)
);


-- (3). Добавляем данные: 13 заказов от 8 клиентов
-- У нескольких клиентов по 2 заказа: Анна (1,2), Иван (3,12), Олег (4,13), Елена (6,11), Василий (9,10)
-- Без заказов остаются: Елизавета Петрова (7) и Артём Лунчиков (10) - нужны для LEFT JOIN / anti-join
INSERT INTO orders (customer_id, order_date, status) VALUES
    (1, TIMESTAMP '2026-12-01 12:30', 'paid'),        -- заказ 1
    (1, TIMESTAMP '2026-12-05 10:05', 'paid'),        -- заказ 2
    (2, TIMESTAMP '2026-12-08 18:40', 'shipped'),     -- заказ 3
    (4, TIMESTAMP '2026-12-10 09:15', 'paid'),        -- заказ 4
    (3, TIMESTAMP '2026-12-11 20:22', 'cancelled'),   -- заказ 5 - отменён
    (5, TIMESTAMP '2026-12-12 14:00', 'new'),         -- заказ 6
    (6, TIMESTAMP '2026-12-14 11:45', 'paid'),        -- заказ 7
    (8, TIMESTAMP '2026-12-15 16:10', 'paid'),        -- заказ 8
    (9, TIMESTAMP '2026-12-22 13:05', 'shipped'),     -- заказ 9
    (9, TIMESTAMP '2026-12-22 17:50', 'paid'),        -- заказ 10
    (5, TIMESTAMP '2026-12-19 12:20', 'paid'),        -- заказ 11
    (2, TIMESTAMP '2026-12-20 08:35', 'cancelled'),   -- заказ 12 - отменён
    (4, TIMESTAMP '2026-12-21 09:00', 'new')          -- заказ 13
RETURNING *;


-- (4). 31 позиция 
-- Без продаж оставлены: Шарф (12), Швабра (15), Тапочки (18), Ведро (20), Пепельница (23), Майки (26)
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 13,  2,   50.00), (1, 27,  5,  140.00), (1, 16,  3,   20.00),
    (2, 29,  1,  449.99), (2, 17,  1, 3940.00), (2, 30,  4,  199.99),
    (3, 22,  2,  399.00), (3, 21,  6,   89.99), (3, 28,  3,  187.99),
    (4, 19,  1,  650.00), (4, 24,  2,  278.00),
    (5, 25,  5,   21.00), (5,  8,  1,  560.00),
    (6, 14,  4,  179.99), (6, 27,  2,  140.00), (6, 30,  1,  199.99),
    (7,  1, 10,   38.94), (7,  5,  5,   28.49), (7,  9,  4,   54.14),
    (8,  2,  1, 1199.99), (8,  3,  1,  899.99),
    (9,  4,  2,  409.99), (9,  6, 20,   30.00),
    (10,10,  5,  266.00), (10, 9, 10,   54.14),
    (11, 7, 10,   89.00), (11, 6,  5,   30.00),
    (12,11,  1,  440.00), (12, 8,  2,  560.00),
    (13,14,  2,  179.99), (13,24,  1,  278.00)
RETURNING *;

-- unit_price = актуальная цена товара из products на момент продажи

/*
(5). Обязательная проверка FOREIGN KEY: заказ с несуществующим клиентом
Ожидаемый результат: ОШИБКА выполнения, заказ не создаётся.
Причина: FK требует существования customer_id 999 в customers; несуществующую связь
создать нельзя - целостность защищается на уровне таблицы, а не запросов
INSERT INTO orders (customer_id, order_date, status)
VALUES (999, CURRENT_TIMESTAMP, 'new');
*/

-- (6). INNER JOIN 2 таблиц: заказы + имена клиентов
SELECT o.order_id, o.order_date, o.status, c.full_name, c.city
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;
-- Ожидаемый результат: 13 строк - все заказы имеют валидного клиента.
-- INNER JOIN показывает только найденные пары; клиент без заказов (Елизавета, Артём)
-- сюда попасть не может - но и потерять нам нечего: несуществующих клиентов у заказов нет


-- (7). INNER JOIN 4 таблиц: клиент + заказ + товар + количество + цена
SELECT c.full_name, o.order_id, o.status, p.product_name,
       oi.quantity, oi.unit_price
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
ORDER BY o.order_id, oi.order_item_id;
-- Ожидаемый результат: 31 строка, одна строка = одна позиция заказа.
-- Повторы имени клиента и номера заказа нормальны - следствие кардинальности 1->N->N,
-- DISTINCT здесь применять не нужно


-- (8). LEFT JOIN: полный список клиентов с количеством заказов
SELECT c.customer_id, c.full_name, c.is_active,
       COUNT(o.order_id) AS orders_count   -- ненулевой ключ правой таблицы, а не COUNT(*)
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name, c.is_active
ORDER BY orders_count DESC, c.full_name;
-- Ожидаемый результат: все 10 клиентов; Елизавета Петрова и Артём Лунчиков - 0 заказов.
-- LEFT JOIN сохраняет левую таблицу полностью; отсутствие связи само стало информацией


-- (9). Anti-join: клиенты без заказов и товары без продаж
-- клиенты без заказов
SELECT c.customer_id, c.full_name, c.city, c.is_active
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;
-- Ожидаемый результат: Елизавета Петрова (7) и Артём Лунчиков (10) - оба is_active = false

-- товары без продаж
SELECT p.product_id, p.sku, p.product_name, p.category, p.price, p.stock_quantity
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL
ORDER BY p.product_id;
-- Ожидаемый результат: Шарф (12), Швабра (15), Тапочки (18), Ведро (20),
-- Пепельница (23), Майки (26)


-- (10). ON vs WHERE: разница на фильтре status
-- Вариант А: все клиенты + только их paid-заказы (условие правой таблицы в ON)
SELECT c.full_name, o.order_id, o.status
FROM customers c
LEFT JOIN orders o
    ON o.customer_id = c.customer_id
   AND o.status = 'paid'
ORDER BY c.customer_id;

-- Ожидаемый результат: все 10 клиентов. У Ивана Петрова только shipped и cancelled,
-- у Марии Волковой - только cancelled: оба остаются в результате со строкой NULL,
-- как и клиенты вообще без заказов

-- Вариант Б: то же условие в WHERE - клиенты без paid-заказов исчезают
SELECT c.full_name, o.order_id, o.status
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.status = 'paid'
ORDER BY c.customer_id;
-- Ожидаемый результат: 7 строк по paid-заказам, но клиентов только 6:
-- Анна, Олег, Елена, Максим, Николай, Василий. Иван, Мария, Елизавета и Артём исчезли:
-- их строки с NULL не прошли WHERE. Запросы отвечают на разные вопросы


-- (11). COUNT(*) против COUNT(o.order_id) после LEFT JOIN
SELECT
    c.full_name,
    COUNT(*)          AS count_star,     -- клиент без заказов получит 1 (сохранена левая строка)
    COUNT(o.order_id) AS real_orders     -- клиент без заказов получит 0 (NULL не считается)
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY real_orders DESC, c.full_name;
-- COUNT(*) опасен после LEFT JOIN: несуществующий заказ посчитан как один


-- (12). Контроль: число строк до и после JOIN
SELECT COUNT(*) AS orders_rows      FROM orders;        -- ожидаем 13
SELECT COUNT(*) AS order_items_rows FROM order_items;   -- ожидаем 31

SELECT COUNT(*) AS joined_rows,                            -- ожидаем 31 (все позиции с валидным заказом)
       COUNT(DISTINCT o.order_id) AS distinct_orders,      -- ожидаем 13 заказов
       SUM(oi.quantity) AS units_total                     -- ожидаем 122 единицы товара
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id;
-- Контроль: joined_rows = числу строк order_items; расхождение - сигнал о потере строк


-- АНАЛИТИЧЕСКИЕ ОТЧЁТЫ (7 штук поверх связанных таблиц)

-- (13). Отчёт 1. Сумма каждого заказа: позиции сворачиваются в заказ
SELECT o.order_id, o.status, c.full_name,
       SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.status, c.full_name
ORDER BY order_total DESC;
-- Ожидаемый результат: топ - заказ 2 Анны Смирновой (дрель + клавиатура + вафли),
-- далее заказ 8 Николая Ванюкова. Внизу - отменённые и новые заказы


-- (14). Отчёт 2. Количество заказов и сумма покупок каждого клиента
SELECT c.full_name, c.city,
       COUNT(DISTINCT o.order_id) AS orders,          -- заказы, а не позиции
       SUM(oi.quantity) AS units,                     -- купленные единицы
       SUM(oi.quantity * oi.unit_price) AS revenue    -- сумма покупок
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.full_name, c.city
ORDER BY revenue DESC;
-- Елизаветы и Артёма в отчёте нет - INNER JOIN: клиент без заказов для вопроса
-- "кто покупал" не релевантен.Иван "купил" и в отменённом заказе 12 -
-- для денег это надо фильтровать


-- (15). Отчёт 3. Проданные единицы и выручка по товарам
SELECT p.product_name, p.category,
       SUM(oi.quantity) AS units_sold,                -- физические единицы, не строки!
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue DESC;
-- Ожидаемый результат: топ - Эл. дрель (1 единица, 3940.00), Шапка (3 единицы, 1680.00),
-- Колбаса (5 единиц, 1330.00). Хлеб: 14 единиц (4 + 10) при двух строках-позициях -
-- COUNT(*) дал бы 2, а не 14


-- (16). Отчёт 4. Выручка по категориям с HAVING: только значимые категории
SELECT p.category,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status IN ('paid','shipped')                 -- только реальные продажи
GROUP BY p.category
HAVING SUM(oi.quantity * oi.unit_price) >= 1000      -- агрегатное условие - только HAVING
ORDER BY revenue DESC;
-- Ожидаемый результат: Техника 5695.99, Сладости 4523.91, Пищевые продукты 3417.81,
-- Товары для дома 2099.98. Отпадают: Одежда (60.00 - одни Носки) и группа (null)
-- (539.94 - Кетчуп в заказе 3) именно на HAVING: WHERE не видит агрегат


-- (17). Отчёт 5. Продажи по городам клиентов
SELECT c.city,
       COUNT(DISTINCT o.order_id) AS orders,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status IN ('paid','shipped')
GROUP BY c.city
ORDER BY revenue DESC;
-- Ожидаемый результат: Москва 6049.95, Казань 5041.89, Пермь 3291.38, Самара 1954.41.
-- Казань: Иван (заказ 3) + Елена (заказ 11) + Николай (заказ 8).
-- Замечание к данным: заказ 5 Марии Волковой (Москва) отменён - Москва потеряла 665.00


-- (18). Отчёт 6. Полный каталог с нулевыми продажами: LEFT JOIN + COALESCE
SELECT p.product_id, p.sku, p.product_name, p.category,
       COALESCE(SUM(oi.quantity), 0) AS units_sold,                    -- 0 вместо NULL
       COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS revenue
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.sku, p.product_name, p.category
ORDER BY revenue ASC, p.product_id;
-- Ожидаемый результат: все 30 товаров; наверху с нулями - Шарф, Швабра, Тапочки,
-- Ведро, Пепельница, Майки. Нулевые продажи - управленческая информация о залежавшемся
-- стоке: у Тапочек остаток 7, у Ведра 4, у Майок 21 при цене 510


-- (19). Отчёт 7 (период по order_date): оплаченные заказы за неделю 8-15 декабря
SELECT o.order_id, o.order_date, c.full_name,
       SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_date BETWEEN TIMESTAMP '2026-12-08 00:00' AND TIMESTAMP '2026-12-15 23:59'
  AND o.status = 'paid'
GROUP BY o.order_id, o.order_date, c.full_name
ORDER BY order_total DESC;
-- Ожидаемый результат: заказы 4 (Олег, 1206.00), 8 (Николай, 2099.98), 7 (Максим, 748.41),
-- сумма 4054.39. Заказ 5 Марии (11 декабря) не войдёт - cancelled: период и статус
-- фильтруются независимо


-- (21). Контроль двух отчётов детализацией: сводная цифра должна объясняться исходными строками

-- Контроль А к отчёту 2: все строки покупок Анны Смирновой глазами
SELECT o.order_id, p.product_name, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE c.full_name = 'Анна Смирнова'
ORDER BY o.order_id, oi.order_item_id;
-- Сверяем: 6 позиций, line_total = 860.00 + 5189.95 = 6049.95 - совпадает с revenue отчёта 2

-- Контроль Б к отчёту 4: строки категории 'Техника' по оплаченным и отправленным заказам
SELECT o.order_id, o.status, p.product_name, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE p.category = 'Техника'
  AND o.status IN ('paid','shipped')
ORDER BY o.order_id;
-- Сверяем: 5 позиций (Наушники, Клавиатура, Дрель, Зарядка, Мышь),
-- 100.00 + 449.99 + 3940.00 + 650.00 + 556.00 = 5695.99 - совпадает с revenue категории

/*
ПОЯСНЕНИЯ СЛОВАМИ
INNER JOIN: в результат попадают только строки с найденной парой. Исчезают клиенты без
заказов (Елизавета, Артём) и заказы с несуществующим клиентом - вторых у нас не бывает
благодаря FOREIGN KEY.
LEFT JOIN: сохраняет все строки левой таблицы; там, где пары справа нет, поля правой
таблицы становятся NULL. Нужен, когда отсутствие связи - само по себе результат:
клиенты без покупок, товары без продаж.

Самопроверка перед сдачей:
1. FK - ограничение целостности в таблице (запрещает несуществующие связи),
JOIN - операция выборки, которая связи на лету соединяет.
2. Заказ повторяется после JOIN, потому что связь 1->N размножает строку заказа
на каждую позицию - это нормально и лечится GROUP BY, а не DISTINCT.
3. LEFT JOIN нужен, когда левый набор должен остаться полным: клиенты без заказов,
товары без продаж, anti-join сценарии.
4. COUNT(*) после LEFT JOIN опасен: клиент без заказов получает 1 вместо 0 -
считать надо ненулевой ключ правой таблицы.
5. Условие правой таблицы в ON выбирает, какую правую строку искать, сохраняя левую;
то же условие в WHERE фильтрует уже собранный результат и отбрасывает NULL-строки.
*/