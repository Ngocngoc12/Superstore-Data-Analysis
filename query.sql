--1. Doanh thu theo tháng, năm
WITH sales AS (
    SELECT
        DATE_PART('year', i.invoice_date) AS year,
        DATE_PART('month', i.invoice_date) AS month,
        SUM(i.total) AS revenue
    FROM invoice i
    GROUP BY 1, 2
)
SELECT * 
FROM sales
ORDER BY year, month;

--2. Top 10 sản phẩm bán chạy nhất (có thêm Album + Artist)
-- Top 10 sản phẩm bán chạy nhất
WITH product_sales AS (
    SELECT
        t.name AS track_name,
        a.title AS album,
        ar.name AS artist,
        SUM(ii.quantity) AS total_quantity,
        SUM(ii.unit_price * ii.quantity) AS total_revenue
    FROM invoice_line ii
    JOIN track t ON ii.track_id = t.track_id
    JOIN album a ON t.album_id = a.album_id
    JOIN artist ar ON a.artist_id = ar.artist_id
    GROUP BY t.name, a.title, ar.name
)
SELECT *
FROM (
    SELECT 
        track_name,
        album,
        artist,
        total_quantity,
        total_revenue,
        ROW_NUMBER() OVER (ORDER BY total_quantity DESC, total_revenue DESC) AS row_num
    FROM product_sales
) ranked
WHERE row_num <= 10
ORDER BY total_quantity DESC, total_revenue DESC;


--3. Top 10 khách hàng giá trị cao nhất
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        SUM(i.total) AS total_spent
    FROM customer c
    JOIN invoice i ON c.customer_id = i.customer_id
    GROUP BY c.customer_id, customer_name
)
SELECT *
FROM (
    SELECT 
        customer_id,
        customer_name,
        total_spent,
        ROW_NUMBER() OVER (ORDER BY total_spent DESC) AS row_num
    FROM customer_revenue
) ranked
WHERE row_num <= 10;

--4. Tỷ lệ tăng trưởng doanh thu theo quý
WITH revenue_quarter AS (
    SELECT
        DATE_PART('year', i.invoice_date) AS year,
        DATE_PART('quarter', i.invoice_date) AS quarter,
        SUM(i.total) AS revenue
    FROM invoice i
    GROUP BY 1, 2
)
SELECT
    year,
    quarter,
    revenue,
    LAG(revenue) OVER (ORDER BY year, quarter) AS prev_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year, quarter)) 
        / NULLIF(LAG(revenue) OVER (ORDER BY year, quarter), 0) * 100, 
    2) AS growth_rate_percent
FROM revenue_quarter
ORDER BY year, quarter;
