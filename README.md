# SQL-запросы для SQLite

Набор SQL-запросов для работы с таблицами `products` и `orders`.

## Схема базы данных

### Таблица `products`

| Поле | Тип | Описание |
|---|---|---|
| `product_id` | `INTEGER` | Первичный ключ продукта |
| `product_name` | `TEXT` | Название продукта |
| `category` | `TEXT` | Категория продукта |
| `price` | `REAL` | Цена продукта |
| `stock_quantity` | `INTEGER` | Количество продукта на складе |

### Таблица `orders`

| Поле | Тип | Описание |
|---|---|---|
| `order_id` | `INTEGER` | Первичный ключ заказа |
| `product_id` | `INTEGER` | Идентификатор продукта |
| `quantity` | `INTEGER` | Количество заказанных единиц |
| `order_date` | `TEXT` | Дата заказа |

Связь между таблицами:
orders.product_id → products.product_id

## Файл `queries.sql`

Файл содержит примеры следующих операций:

- выборка всех продуктов;
- поиск продукта по идентификатору;
- фильтрация по категории;
- сортировка результатов;
- ограничение количества строк через `LIMIT`;
- поиск топ-N продуктов по цене;
- агрегатные функции `COUNT`, `AVG` и `SUM`;
- группировка через `GROUP BY`;
- фильтрация групп через `HAVING`;
- поиск по шаблону через `LIKE`;
- регистронезависимый поиск через `UPPER(column) LIKE`;
- объединение таблиц через `JOIN`;
- сводка заказов по продуктам и категориям;
- проверка некорректных данных;
- безопасные примеры `UPDATE`, `INSERT` и `DELETE`.

## Примеры запросов

### Топ-10 продуктов по цене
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

### Агрегация по категориям
SELECT
    category,
    COUNT(*) AS product_count,
    AVG(price) AS average_price
FROM products
GROUP BY category
HAVING COUNT(*) > 5
ORDER BY product_count DESC, category;

### Поиск по шаблону

SELECT
    product_id,
    product_name,
    category,
    price,
    stock_quantity
FROM products
WHERE UPPER(product_name) LIKE 'ABC%'
ORDER BY product_name;

Запуск в DBeaver
Откройте подключение к базе SQLite.
Создайте или откройте файл queries.sql.
Убедитесь, что выбран нужный SQLite-каталог.
Выполните отдельный запрос или весь скрипт.
Перед выполнением INSERT, UPDATE и DELETE проверьте условие WHERE.
Важное замечание
Запросы INSERT, UPDATE и DELETE в файле queries.sql рекомендуется оставлять закомментированными до тех пор, пока не проверены их условия и целевые записи.
