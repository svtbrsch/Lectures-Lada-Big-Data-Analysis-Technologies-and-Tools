-- Практическая работа

-- Проверка по исходным строкам:
-- Сравнить COUNT групп с общим COUNT
-- Сравнить SUM групп с общей SUM при одинаковом фильтре
-- Выбрать одну категорию и проверить строки обычным SELECT (этот запрос)
-- Проверить NULL и граничные значения
-- Подписать фильтры и формулу метрики

-- Таблица products создана и заполнена в файле lecture 2 (30 товаров), продолжаем работу с ней

-- 1. Профиль таблицы: COUNT, SUM, AVG, MIN, MAX по всему каталогу
SELECT COUNT(*) AS all_products,                    -- всего товаров
       SUM(stock_quantity) AS total_units,          -- всего единиц на складе
       ROUND(AVG(price),2) AS avg_price,            -- средняя цена по каталогу
       MIN(price) AS min_price,                     -- самая дешёвая позиция
       MAX(price) AS max_price                      -- самая дорогая позиция
FROM products;

-- 2. Агрегаты только активных товаров: тот же профиль, но с фильтром
SELECT COUNT(*) AS active_products,                 -- активных товаров
       SUM(stock_quantity) AS active_units,         -- их суммарный остаток
       SUM(price * stock_quantity) AS active_inventory_value, -- деньги в остатках активного каталога
       ROUND(AVG(price),2) AS avg_active_price,     -- их средняя цена
       MIN(price) AS min_price,                     -- минимальная цена среди активных
       MAX(price) AS max_price                      -- максимальная цена среди активных
FROM products
WHERE is_active = true;                             -- фильтр строк ДО агрегации

-- Контроль: active_products <= all_products из запроса 1, разница - неактивные товары


-- 3. Отчёт по категориям через GROUP BY
SELECT category,
       COUNT(*) AS products_count,                  -- сколько товаров в категории
       SUM(stock_quantity) AS units,                -- сколько единиц в категории на складе
       ROUND(AVG(price),2) AS avg_price,            -- средняя цена категории
       MIN(price) AS min_price,                     -- дешёвый край категории
       MAX(price) AS max_price                      -- дорогой край категории
FROM products
GROUP BY category                                   -- NULL-категория соберётся в отдельную группу
ORDER BY products_count DESC;

-- Ожидаемый результат: 'Техника' и 'Товары для дома' - самые большие группы,
-- группа (null) - 2 товара ('Кетчуп', 'Майки'), это НЕ ошибка, а корректный отчёт по данным


-- 4. Группировка по двум признакам: категория + активность
SELECT category,
       is_active,
       COUNT(*) AS n
FROM products
GROUP BY category, is_active
ORDER BY category, is_active;

-- Позволяет увидеть, в каких категориях лежит "мёртвый" каталог (is_active = false)


-- 5. HAVING COUNT(*): оставляем только наполненные категории
SELECT category,
       COUNT(*) AS n
FROM products
WHERE is_active = true                  -- только активный каталог
GROUP BY category
HAVING COUNT(*) >= 3                    -- группы, где активных товаров 3 и больше
ORDER BY n DESC;

-- Однотоварные категории (например, однотоварные NULL-группа, если активна) отсеются здесь,
-- а не через WHERE: WHERE не умеет смотреть на агрегат


-- 6. HAVING SUM(stock_quantity): категории с серьёзными складскими запасами
SELECT category,
       SUM(stock_quantity) AS units
FROM products
WHERE is_active = true
GROUP BY category
HAVING SUM(stock_quantity) >= 100       -- группы, где активных единиц на складе от 100
ORDER BY units DESC;

-- Здесь 'Носки' (247 шт) вытянут 'Одежду', а 'Тапочки' (7 шт) на группу не повлияют
-- Ожидаемый результат: 'Одежда' проходит за счёт носков и колец, малочисленные группы отпадут


-- 7. FILTER: активные / неактивные / нулевой остаток одним запросом
SELECT COUNT(*) AS total,                                        -- весь каталог
       COUNT(*) FILTER (WHERE is_active) AS active,              -- активные
       COUNT(*) FILTER (WHERE NOT is_active) AS inactive,        -- неактивные
       COUNT(*) FILTER (WHERE stock_quantity = 0) AS zero_stock  -- с нулевым остатком
FROM products;

-- Контроль: active + inactive = total, это встроенная самопроверка отчёта


-- 8. CASE: ценовые сегменты каталога
SELECT CASE
         WHEN price < 200 THEN 'Бюджет'      -- до 200 р
         WHEN price < 1000 THEN 'Средний'    -- от 200 до 1000 р
         ELSE 'Высокий'                      -- от 1000 р и выше
       END AS segment,
       COUNT(*) AS n,                        -- сколько товаров в сегменте
       ROUND(AVG(price),2) AS avg_price      -- средняя цена сегмента
FROM products
GROUP BY segment
ORDER BY avg_price;

-- Границы 200/1000 подобраны под наш датасет (цены 20-3940 р): при границах лекции 5000/20000
-- весь каталог свалился бы в один сегмент 'Бюджет' и отчёт потерял смысл.
-- Сегмент не хранится в таблице - это аналитическая модель поверх данных


-- 9. Процент товаров с нулевым остатком по категориям через NULLIF
SELECT category,
       ROUND(100.0 *
             COUNT(*) FILTER (WHERE stock_quantity = 0) /   -- числитель: нулевые остатки в категории
             NULLIF(COUNT(*),0), 2) AS zero_stock_pct       -- знаменатель: все товары категории, NULLIF защищает от деления на 0
FROM products
GROUP BY category
ORDER BY zero_stock_pct DESC NULLS LAST;   -- сверху проблемные категории, NULL-проценты - в конец

-- 100.0 (а не 100) нужен, чтобы деление было десятичным, а не целочисленным


-- 10. Контрольные SELECT по исходным строкам
-- Контроль А: проверяем запрос (3) - все строки категории 'Техника'
SELECT product_id, sku, brand, product_name, price, stock_quantity, is_active
FROM products
WHERE category = 'Техника'
ORDER BY product_id;

-- Сверяем: число строк должно совпасть с products_count группы 'Техника' из запроса (3),
-- среднее цен и сумма остатков из этих строк - с avg_price и units той же группы

-- Контроль Б: проверяем FILTER из запроса (7) - строки с нулевым остатком
SELECT product_id, sku, product_name, category, stock_quantity
FROM products
WHERE stock_quantity = 0
ORDER BY product_id;

-- Число строк этого запроса должно совпасть с zero_stock из запроса (7).
-- Если не совпало - в отчёте ошибка или фильтры разъехались