-- CSV / staging_products / проверка / products

COPY products (sku, product_name, category, price, discount_percent, stock_quanity)
FROM 'E:/study/products.csv' -- указать точный путь к файлу (лучше использовать прямые слэши '/')
WITH (FORMAT CSV, HEADER true, ENCODING 'UTF8');

SELECT sku, COUNT(*) -- Проверка повторов артикула
FROM products
GROUP BY sku
HAVING COUNT(*) > 1;

SELECT * FROM products
ORDER BY product_id ASC;