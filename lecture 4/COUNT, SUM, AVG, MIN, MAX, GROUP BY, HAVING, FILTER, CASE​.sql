-- 1. Базовые агрегаты: один набор строк - один набор показателей
SELECT COUNT(*) AS n,                          -- количество строк в таблице
       SUM(stock_quantity) AS units,           -- сумма остатков по всем товарам
       ROUND(AVG(price),2) AS avg_price,       -- средняя цена, округлённая до 2 знаков
       MIN(price) AS min_price,                -- минимальная цена
       MAX(price) AS max_price                 -- максимальная цена
FROM products;


-- 2. COUNT(*) и COUNT(column): NULL меняет результат подсчёта
SELECT COUNT(*) AS all_rows,                   -- все строки таблицы, включая товары с NULL-категорией
       COUNT(category) AS known_category,      -- только строки, где category НЕ NULL
       COUNT(DISTINCT category) AS categories  -- уникальные непустые значения категории
FROM products;

-- Ожидаемый результат:
-- all_rows = 30, known_category = 28 (у 'Кетчупа' и 'Маек' категория NULL, они не считаются),
-- COUNT(DISTINCT category) посчитает только реально существующие категории, NULL в список не попадает


-- 3. SUM и стоимость остатков: агрегировать можно вычисляемое выражение
SELECT SUM(stock_quantity) AS units,               -- сколько всего единиц на складе
       SUM(price * stock_quantity) AS inventory_value -- сколько денег "заморожено" в остатках
FROM products
WHERE is_active = true;

-- WHERE сначала отбирает строки, SUM потом их складывает.
-- Формула метрики (price * stock_quantity) должна быть понятна пользователю отчёта


-- 4. AVG, MIN и MAX: быстрый профиль числового столбца
SELECT ROUND(AVG(price),2) AS avg_price,   -- средняя цена
       MIN(price) AS min_price,            -- дешёвый край диапазона
       MAX(price) AS max_price             -- дорогой край диапазона
FROM products;

-- Среднее чувствительно к дорогим выбросам (дрель за 3940 тянет его вверх),
-- MIN/MAX помогают проверить, в каком диапазоне вообще лежат данные
-- AVG игнорирует NULL, а NULL в price у нас нет


-- 5. GROUP BY: один показатель -> показатель для каждой группы
SELECT category,
       COUNT(*) AS products_count,             -- сколько товаров в категории
       ROUND(AVG(price),2) AS avg_price        -- средняя цена в категории
FROM products
GROUP BY category
ORDER BY products_count DESC;

-- Одна строка результата = одна группа.
-- Агрегаты считаются ВНУТРИ группы.
-- Обычные столбцы SELECT должны входить в GROUP BY, иначе ошибка


-- 6. GROUP BY + WHERE: сначала фильтр строк, потом группировка
SELECT category,
       COUNT(*) AS n,                    -- число АКТИВНЫХ товаров в категории
       SUM(stock_quantity) AS units      -- остатки только активных товаров
FROM products
WHERE is_active = true
GROUP BY category
ORDER BY units DESC;

-- Неактивные товары в отчёт не попадают.
-- Название отчёта должно отражать фильтр: "активный каталог", а не "всё подряд".
-- Контроль: сумма групп = общему итогу при одинаковом охвате


-- 7. Группировка по двум признакам: категория + активность
SELECT category, is_active, COUNT(*) AS n   -- группа = комбинация значений двух столбцов
FROM products
GROUP BY category, is_active
ORDER BY category, is_active;

-- Чем больше измерений — тем детальнее отчёт.
-- Для каждой категории получим строки с is_active = true и false отдельно.
-- Детализация должна соответствовать вопросу: не нужно группировать по 5 полям, если вопрос про 2


-- 8. Группы из выражений: CASE создаёт аналитический сегмент
SELECT CASE
         WHEN price < 5000 THEN 'Бюджет'      -- если цена меньше 5000 - бюджетный сегмент
         WHEN price < 20000 THEN 'Средний'    -- иначе, если меньше 20000 - средний
         ELSE 'Высокий'                       -- всё остальное - высокий
       END AS segment,
       COUNT(*) AS n
FROM products
GROUP BY segment;                             -- в PostgreSQL можно группировать по имени выходного столбца

-- Сегмент не обязан храниться в таблице — он вычисляется на лету.
-- Границы — часть аналитической модели: изменили границы -> изменились группы.
-- ВАЖНО: с нашими данными (максимальная цена 3940) все товары уйдут в 'Бюджет',
-- границу 5000 надо осознанно снизить под свой датасет (в практике сделаю 200/1000)


-- 9. HAVING: WHERE фильтрует строки, HAVING — группы
SELECT category, COUNT(*) AS n
FROM products
WHERE is_active = true              -- 1. отбираем только активные товары
GROUP BY category                   -- 2. собираем группы по категориям
HAVING COUNT(*) >= 3                -- 3. оставляем только группы, где 3 и более товаров
ORDER BY n DESC;                    -- 4. сортируем по количеству по убыванию

-- WHERE работает ДО GROUP BY, HAVING — ПОСЛЕ.
-- Если в условии участвует агрегат (COUNT/SUM/AVG) — это точно HAVING


-- 10. WHERE ≠ HAVING: два похожих запроса отвечают на разные вопросы
-- Вариант А: сначала исключаем дешёвые строки, потом считаем среднее
SELECT category, AVG(price)
FROM products
WHERE price > 10000        -- в нашу таблицу попадут только дрель (3940 - не попадёт!) ... по факту ни одна строка
GROUP BY category;
-- Ответ на вопрос: "Какова средняя цена ДОРОГИХ товаров в каждой категории?"

-- Вариант Б: считаем среднее по всем строкам, потом оставляем группы с высокой средней
SELECT category, AVG(price)
FROM products
GROUP BY category
HAVING AVG(price) > 10000; -- у нас таких категорий нет, вернётся 0 строк
-- Ответ на вопрос: "Какие категории в ЦЕЛОМ дорогие (их среднее выше 10000)?"

-- Результаты различаются: WHERE отбрасывает отдельные строки до группировки,
-- HAVING отбрасывает уже готовые группы. При данных лекции оба запроса вернут 0 строк,
-- но по разным причинам — это видно, если подставить реалистичные границы (в практике)


-- 11. Полный агрегатный конвейер: фильтр строк -> группы -> фильтр групп -> сортировка
SELECT category,
       COUNT(*) AS n,                              -- товаров в группе
       SUM(stock_quantity) AS units,               -- суммарный остаток группы
       ROUND(AVG(price),2) AS avg_price            -- средняя цена группы
FROM products
WHERE is_active = true AND price > 1000            -- ШАГ 1: строки — только активные дороже 1000
GROUP BY category                                  -- ШАГ 2: группировка по категориям
HAVING COUNT(*) >= 2 AND SUM(stock_quantity) >= 10 -- ШАГ 3: группы — от 2 товаров и от 10 единиц на складе
ORDER BY avg_price DESC;                           -- ШАГ 4: сортировка по средней цене по убыванию

-- Порядок выполнения: FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY


-- 12. FILTER: несколько условных агрегатов в одной строке
SELECT COUNT(*) AS total,                                        -- всего товаров
       COUNT(*) FILTER (WHERE is_active) AS active,              -- из них активных
       COUNT(*) FILTER (WHERE NOT is_active) AS inactive,        -- из них неактивных
       COUNT(*) FILTER (WHERE stock_quantity = 0) AS zero_stock  -- из них с нулевым остатком
FROM products;

-- FILTER — расширение PostgreSQL: одна строка результата, несколько условий внутри неё


-- 13. FILTER внутри GROUP BY: отчёт "проблем" по категориям
SELECT category,
       COUNT(*) AS total,                                           -- всего товаров в категории
       COUNT(*) FILTER (WHERE stock_quantity = 0) AS zero_stock,    -- сколько из них "под ноль"
       COUNT(*) FILTER (WHERE price > 50000) AS expensive           -- сколько дорогих (у нас таких нет)
FROM products
GROUP BY category
ORDER BY zero_stock DESC;          -- сверху категории с наибольшим числом нулевых остатков


-- 14. Проценты и NULLIF: защищаем расчёт от деления на ноль
SELECT category,
       ROUND(100.0 *
             COUNT(*) FILTER (WHERE stock_quantity = 0) /   -- числитель: сколько товаров с нулевым остатком
             NULLIF(COUNT(*),0), 2) AS zero_stock_pct       -- знаменатель: всего товаров в категории
FROM products
GROUP BY category;

-- NULLIF(COUNT(*),0) вернёт NULL, если в категории 0 строк, — деление на NULL даст NULL,
-- а не ошибку "division by zero". Числитель и знаменатель надо уметь назвать словами


-- 15. CASE как условный агрегат: альтернатива FILTER и основа сложных расчётов
SELECT category,
       SUM(CASE WHEN is_active THEN 1 ELSE 0 END) AS active,           -- считаем единицы по условию
       SUM(CASE WHEN stock_quantity = 0 THEN 1 ELSE 0 END) AS zero_stock
FROM products
GROUP BY category;

-- Логика: для каждой строки CASE возвращает 1 или 0, SUM складывает — получаем счётчик.
-- То же самое, что FILTER, но работает и в СУБД без поддержки FILTER


-- 16. Как проверять агрегатный отчёт: сводная цифра должна объясняться исходными строками
SELECT * -- выводим все поля
FROM products
WHERE category = 'Техника' -- у нас нет категории 'Аксессуары' из лекции, берём свою
ORDER BY product_id;
