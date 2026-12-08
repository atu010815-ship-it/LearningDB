-- queries.sql
-- SQLite 3.54.0
 
 
-- ============================================
-- PRODUCTS
-- ============================================
 
-- Все продукты
SELECT
    product_id,
    product_name,
    category,
    price,
    stock_quantity
FROM products
ORDER BY product_id;
 
 
-- Поиск продукта по идентификатору
SELECT
    product_id,
    product_name,
    category,
    price,
    stock_quantity
FROM products
WHERE product_id = 150;
 
 
-- Поиск продуктов по категории
SELECT
    product_id,
    product_name,
    category,
    price,
    stock_quantity
FROM products
WHERE category = 'Electronics'
ORDER BY product_name;
 
 
-- Продукты с низким остатком
SELECT
    product_id,
    product_name,
    stock_quantity
FROM products
WHERE stock_quantity <= 10
ORDER BY stock_quantity, product_name;
 
 
-- Средняя цена продуктов по категориям
SELECT
    category,
    COUNT(*) AS product_count,
    AVG(price) AS average_price
FROM products
GROUP BY category
ORDER BY category;
 
 
-- Общая стоимость текущих запасов по продуктам
SELECT
    product_id,
    product_name,
    price,
    stock_quantity,
    price * stock_quantity AS inventory_value
FROM products
ORDER BY inventory_value DESC;
 
 
-- Топ-10 продуктов по цене
SELECT
    product_id,
    product_name,
    category,
    price,
    stock_quantity
FROM products
WHERE price IS NOT NULL
ORDER BY price DESC, product_id
LIMIT 10;
 
 
-- Количество и средняя цена продуктов по категориям.
-- Показываются только категории более чем с 5 продуктами.
SELECT
    category,
    COUNT(*) AS product_count,
    AVG(price) AS average_price
FROM products
GROUP BY category
HAVING COUNT(*) > 5
ORDER BY product_count DESC, category;
 
 
-- Поиск продуктов по шаблону без учета регистра.
-- Поиск названий, начинающихся с То.
SELECT
    product_id,
    product_name,
    category,
    price,
    stock_quantity
FROM products
WHERE UPPER(product_name) LIKE 'То%'
ORDER BY product_name;
 
 
-- ============================================
-- ORDERS
-- ============================================
 
-- Все заказы
SELECT
    order_id,
    product_id,
    quantity,
    order_date
FROM orders
ORDER BY order_date, order_id;
 
 
-- Заказы с информацией о продуктах
SELECT
    o.order_id,
    o.order_date,
    p.product_id,
    p.product_name,
    p.category,
    o.quantity,
    p.price,
    o.quantity * p.price AS order_value
FROM orders AS o
JOIN products AS p
    ON p.product_id = o.product_id
ORDER BY o.order_date, o.order_id;
 
 
-- Заказы конкретного продукта
SELECT
    o.order_id,
    o.product_id,
    p.product_name,
    o.quantity,
    o.order_date
FROM orders AS o
JOIN products AS p
    ON p.product_id = o.product_id
WHERE o.product_id = 153
ORDER BY o.order_date, o.order_id;
 
 
-- Количество заказов и проданных единиц по продуктам
SELECT
    p.product_id,
    p.product_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.quantity), 0) AS units_sold
FROM products AS p
LEFT JOIN orders AS o
    ON o.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY units_sold DESC, p.product_id;
 
 
-- Выручка по продуктам
SELECT
    p.product_id,
    p.product_name,
    COALESCE(SUM(o.quantity), 0) AS units_sold,
    COALESCE(SUM(o.quantity * p.price), 0) AS revenue
FROM products AS p
LEFT JOIN orders AS o
    ON o.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY revenue DESC;
 
 
-- Сводка заказов по категориям и товарам
-- Сумма рассчитывается как quantity * price.
SELECT
    p.category,
    p.product_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.quantity) AS total_quantity,
    SUM(o.quantity * p.price) AS category_product_total
FROM orders AS o
JOIN products AS p
    ON p.product_id = o.product_id
GROUP BY
    p.category,
    p.product_name
ORDER BY
    p.category,
    category_product_total DESC;
 
 
-- Общая сумма заказов по категориям
SELECT
    p.category,
    COUNT(o.order_id) AS order_count,
    SUM(o.quantity) AS total_quantity,
    SUM(o.quantity * p.price) AS category_total
FROM orders AS o
JOIN products AS p
    ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY category_total DESC;
 
 
-- ============================================
-- ПРОВЕРКИ ДАННЫХ
-- ============================================
 
-- Заказы, у которых отсутствует соответствующий продукт
SELECT
    o.order_id,
    o.product_id,
    o.quantity,
    o.order_date
FROM orders AS o
LEFT JOIN products AS p
    ON p.product_id = o.product_id
WHERE p.product_id IS NULL;
 
 
-- Заказы с некорректным количеством
SELECT
    order_id,
    product_id,
    quantity,
    order_date
FROM orders
WHERE quantity IS NULL
   OR quantity <= 0;
 
 
-- Продукты с некорректной ценой или остатком
SELECT
    product_id,
    product_name,
    price,
    stock_quantity
FROM products
WHERE price IS NULL
   OR price < 0
   OR stock_quantity IS NULL
   OR stock_quantity < 0;
 
 
-- ============================================
-- ИЗМЕНЕНИЕ ДАННЫХ
-- ============================================
 
-- Безопасное удаление продукта с точным идентификатором.
-- Перед выполнением проверьте, что продукт действительно тестовый.
-- DELETE FROM products
-- WHERE product_id = 153;
 
 
-- Безопасное обновление остатка продукта.
-- UPDATE products
-- SET stock_quantity = 0
-- WHERE product_id = 153
--   AND stock_quantity IS NOT NULL;
 
 
-- Вставка продукта.
-- INSERT INTO products (
--     product_id,
--     product_name,
--     category,
--     price,
--     stock_quantity
-- )
-- VALUES (
--     153,
--     'Test product',
--     'Test',
--     0.0,
--     0
-- );
 
 
-- ============================================
-- БЕЗОПАСНОЕ УДАЛЕНИЕ В ТРАНЗАКЦИИ
-- ============================================
 
-- Перед удалением проверить связанные заказы:
-- SELECT
--     order_id,
--     product_id,
--     quantity,
--     order_date
-- FROM orders
-- WHERE product_id = 153;
 
 
-- Если связанных заказов нет:
-- BEGIN TRANSACTION;
 
-- DELETE FROM products
-- WHERE product_id = 153;
 
-- Проверить результат:
-- SELECT
--     product_id,
--     product_name,
--     category,
--     price,
--     stock_quantity
-- FROM products
-- WHERE product_id = 153;
 
-- Подтвердить удаление:
-- COMMIT;
 
-- Или отменить удаление:
-- ROLLBACK;