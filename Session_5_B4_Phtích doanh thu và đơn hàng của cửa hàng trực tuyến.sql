CREATE TABLE customers
(
    customer_id   SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    city          VARCHAR(50)
);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customers (customer_id),
    order_date   DATE,
    total_amount NUMERIC(10, 2)
);

CREATE TABLE order_items
(
    item_id      SERIAL PRIMARY KEY,
    order_id     INT REFERENCES orders (order_id),
    product_name VARCHAR(100),
    quantity     INT,
    price        NUMERIC(10, 2)
);

INSERT INTO customers (customer_name, city)
VALUES
    ('Nguyễn Văn A', 'Hà Nội'),
    ('Trần Thị B', 'Đà Nẵng'),
    ('Lê Văn C', 'Hồ Chí Minh'),
    ('Phạm Thị D', 'Hà Nội');
INSERT INTO orders (order_id, customer_id, order_date, total_amount)
VALUES
    (101, 1, '2024-12-20', 3000),
    (102, 2, '2025-01-05', 1500),
    (103, 1, '2025-02-10', 2500),
    (104, 3, '2025-02-15', 4000),
    (105, 4, '2025-03-01', 800);
INSERT INTO orders (order_id, customer_id, order_date, total_amount)
VALUES
    (106, 3, '2024-12-26', 12000);
INSERT INTO order_items (order_id, product_name, quantity, price)
VALUES
    (101, 1, 2, 1500),
    (102, 2, 1, 1500),
    (103, 3, 5, 500),
    (104, 2, 4, 1000);

-- 1. ALIAS: Hiển thị danh sách tất cả các đơn hàng với các cột:
-- Tên khách (customer_name)
-- Ngày đặt hàng (order_date)
-- Tổng tiền (total_amount)
SELECT c.customer_name AS "Tên Khách",
       o.order_date "Ngày đặt hàng",
       o.total_amount "Tổng tiền"
FROM customers c
JOIN orders o on c.customer_id = o.customer_id;

-- 2. Aggregate Functions: Tính các thông tin tổng hợp:
-- Tổng doanh thu (SUM(total_amount))
-- Trung bình giá trị đơn hàng (AVG(total_amount))
-- Đơn hàng lớn nhất (MAX(total_amount))
-- Đơn hàng nhỏ nhất (MIN(total_amount))
-- Số lượng đơn hàng (COUNT(order_id))

SELECT SUM(total_amount) AS "Tổng doanh thu",
       AVG(total_amount) AS "Trung bình giá trị đơn hàng",
       MAX(total_amount) AS "Đơn hàng lớn nhất",
       MIN(total_amount) AS "Đơn hàng nhỏ nhất",
       COUNT(order_id) AS "Số lượng đơn hàng"
FROM orders o;

-- 3. GROUP BY / HAVING: Tính tổng doanh thu theo từng thành phố
-- chỉ hiển thị những thành phố có tổng doanh thu lớn hơn 10.000
SELECT c.city, SUM(o.total_amount)
FROM customers c JOIN orders o on c.customer_id = o.customer_id
GROUP BY c.city
HAVING SUM(o.total_amount) > 10000;

-- 4. JOIN: Liệt kê tất cả các sản phẩm đã bán, kèm:
-- Tên khách hàng
-- Ngày đặt hàng
-- Số lượng và giá
-- (JOIN 3 bảng customers, orders, order_items)
SELECT c.customer_name, o.order_date, oi.quantity, oi.price
FROM customers c
JOIN orders o on c.customer_id = o.customer_id
JOIN order_items oi on o.order_id = oi.order_id;

-- 5. Subquery: Tìm tên khách hàng có tổng doanh thu cao nhất
-- Gợi ý: Dùng SUM(total_amount) trong subquery để tìm MAX
SELECT c.customer_name, SUM(o.total_amount)
FROM customers c JOIN orders o on c.customer_id = o.customer_id
GROUP BY c.customer_name
HAVING SUM(o.total_amount) >= (SELECT SUM(total_amount) AS total
                               FROM orders o
                               GROUP BY o.customer_id
                               ORDER BY total DESC LIMIT 1);

