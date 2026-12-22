-- Создание таблицы
CREATE TABLE customers (
	customer_id INTEGER PRIMARY KEY,
	full_name VARCHAR(100),
	age INTEGER,
	city VARCHAR(50),
	registration_date DATE,
	total_spent NUMERIC(10,2),
	is_active BOOLEAN
);

-- Заполнение таблицы данными
INSERT INTO customers
	(customer_id, full_name, age, city, registration_date, total_spent, is_active) -- Вписать в таблицу клиенты, в соответствующие столбцы
VALUES
	(1, 'Анна Смирнова', 18, 'Москва', '2026-01-15', 18500.50, false),
	(2, 'Иван Петров', 22, 'Казань', '2026-01-20', 7200.60, true),			-- Валюес (значения), через запятую по соответствию со столбцами
	(3, 'Мария Волкова', 36, 'Москва', '2026-02-03', 12000.20, false),		-- Можно внести сразу несколько строк в таблицу, главное что бы уникальный праймари айди не повторялись
	(4, 'Олег Соколов', 19, 'Самара', '2026-03-26', 6900.50, true),
	(5, 'Елена Орлова', 59, 'Казань', '2026-02-12', 32400.90, true),
	(6, 'Максим Александров', 24, 'Самара', '2026-10-19', 22780.20, true),
	(7, 'Елизавета Петрова', 20, 'Самара', '2026-06-24', 12670.10, false),
	(8, 'Николай Валков', 61, 'Казань', '2026-09-02', 9680.90, true),
	(9, 'Василий Кузьмин', 42, 'Пермь', '2026-12-28', 40640.30, true),
	(10, 'Артём Лучников', 25, 'Пермь', '2026-08-07', 7620.50, false);
	
-- Семь запросов к SELECT

-- Первый: Отображение всех клиентов
SELECT *
FROM customers;

-- Второй запрос: Отображение имя, город, сумма
SELECT full_name, city, total_spent
FROM customers;

-- Третий запрос: Клиенты выбранного города, Казань
SELECT *
FROM customers
WHERE city = 'Казань';

-- Четвёртый запрос: Потраченная сумма > 10000
SELECT *
FROM customers
WHERE total_spent > 10000;

-- Пятый запрос: Только активные
SELECT *
FROM customers
WHERE is_active = true;

-- Шестой запрос: Сортировка суммы затрат клиентов по убыванию
SELECT *
FROM customers
ORDER BY total_spent DESC;

-- Седьмой запрос: Топ 3 по сумме покупок
SELECT *
FROM customers
ORDER BY total_spent DESC
LIMIT 3;

-- Задание повышенной сложности:

-- а) Добавить столбец birth_date и заполнить его через UPDATE
ALTER TABLE customers
ADD COLUMN birth_date DATE;

UPDATE customers AS c
SET birth_date = v.birth_date
FROM (VALUES
    (1,  DATE '2003-06-20'),
    (2,  DATE '1998-11-03'),
    (3,  DATE '2001-02-15'),
    (4,  DATE '1995-07-27'),
    (5,  DATE '2000-05-09'),
    (6,  DATE '1999-09-18'),
    (7,  DATE '2002-03-25'),
    (8,  DATE '1997-06-30'),
    (9,  DATE '2005-10-14'),
    (10, DATE '2004-12-01')
) AS v(customer_id, birth_date)
WHERE c.customer_id = v.customer_id;

-- б) Сформулировать 3 своих запроса к данным

-- Изменим возраст клиента по дате рождения (на 14.12.2026)
UPDATE customers AS c
SET age = v.age
FROM (VALUES
    (1, 23),
    (2, 28),
    (3, 25),
    (4, 31),
    (5, 26),
    (6, 27),
    (7, 24),
    (8, 29),
    (9, 21),
    (10, 22)
) AS v(customer_id, age)
WHERE c.customer_id = v.customer_id;

-- Отобразить топ 5 самых молодых клиентов их даты рождения и возраст
SELECT full_name, birth_date, age
FROM customers
ORDER BY age ASC
LIMIT 5;

-- Отобразить тех, у кого дата регистрации в январе
SELECT full_name, registration_date
FROM customers
WHERE EXTRACT(MONTH FROM registration_date) = 1;

