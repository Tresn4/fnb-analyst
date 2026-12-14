-- F&B Business Performance Analysis
-- Database: fnb_business_analysis.sqlite
-- Catatan:
-- 1) Gunakan net_sales sebagai KPI pendapatan (tidak termasuk pajak).
-- 2) AOV di bawah menggunakan transaksi positif saja.
-- 3) Transaksi bernilai nol tetap dihitung dalam jumlah transaksi dan dilaporkan terpisah.
-- 4) Perbandingan weekday/weekend menggunakan rata-rata penjualan per hari kalender agar jumlah hari berbeda tidak menyesatkan.

-- Q1. KPI keseluruhan
SELECT
    COUNT(*) AS transaction_count,
    SUM(CASE WHEN is_zero_value = 0 THEN 1 ELSE 0 END) AS paid_transaction_count,
    SUM(CASE WHEN is_zero_value = 1 THEN 1 ELSE 0 END) AS zero_value_transaction_count,
    ROUND(SUM(net_sales), 2) AS total_net_sales,
    ROUND(AVG(CASE WHEN is_zero_value = 0 THEN total_amount END), 2) AS avg_paid_transaction_value,
    ROUND(AVG(CASE WHEN is_zero_value = 0 THEN net_sales END), 2) AS avg_paid_net_sales
FROM fact_transaction;

-- Q2. Perbandingan performa outlet
SELECT
    outlet,
    COUNT(*) AS transaction_count,
    SUM(CASE WHEN is_zero_value = 0 THEN 1 ELSE 0 END) AS paid_transactions,
    ROUND(SUM(net_sales), 2) AS net_sales,
    ROUND(100.0 * SUM(net_sales) / (SELECT SUM(net_sales) FROM fact_transaction), 2) AS net_sales_share_pct,
    ROUND(AVG(CASE WHEN is_zero_value = 0 THEN total_amount END), 2) AS avg_paid_transaction_value,
    SUM(CASE WHEN is_zero_value = 1 THEN 1 ELSE 0 END) AS zero_value_transactions
FROM fact_transaction
GROUP BY outlet
ORDER BY net_sales DESC;

-- Q3. Tren bulanan
SELECT
    d.year_month,
    COUNT(t.receipt_number) AS transaction_count,
    ROUND(SUM(t.net_sales), 2) AS net_sales,
    ROUND(AVG(CASE WHEN t.is_zero_value = 0 THEN t.total_amount END), 2) AS avg_paid_transaction_value
FROM fact_transaction t
JOIN dim_date d ON t.date_key = d.date_key
GROUP BY d.year_month
ORDER BY d.year_month;

-- Q4. Weekday vs weekend: bandingkan rata-rata net sales per hari kalender
WITH daily_sales AS (
    SELECT
        d.date,
        d.day_type,
        SUM(t.net_sales) AS daily_net_sales,
        COUNT(t.receipt_number) AS transaction_count
    FROM dim_date d
    LEFT JOIN fact_transaction t ON t.date_key = d.date_key
    GROUP BY d.date, d.day_type
)
SELECT
    day_type,
    COUNT(*) AS calendar_days,
    ROUND(AVG(daily_net_sales), 2) AS avg_net_sales_per_day,
    ROUND(AVG(transaction_count), 2) AS avg_transactions_per_day,
    ROUND(SUM(daily_net_sales), 2) AS total_net_sales
FROM daily_sales
GROUP BY day_type
ORDER BY CASE day_type WHEN 'Weekday' THEN 1 ELSE 2 END;

-- Q5. Weekday vs weekend per outlet
WITH daily_outlet_sales AS (
    SELECT
        d.date,
        d.day_type,
        o.outlet,
        COALESCE(SUM(t.net_sales), 0) AS daily_net_sales,
        COUNT(t.receipt_number) AS transaction_count
    FROM dim_date d
    CROSS JOIN dim_outlet o
    LEFT JOIN fact_transaction t
        ON t.date_key = d.date_key AND t.outlet = o.outlet
    GROUP BY d.date, d.day_type, o.outlet
)
SELECT
    outlet,
    day_type,
    COUNT(*) AS calendar_days,
    ROUND(AVG(daily_net_sales), 2) AS avg_net_sales_per_day,
    ROUND(AVG(transaction_count), 2) AS avg_transactions_per_day
FROM daily_outlet_sales
GROUP BY outlet, day_type
ORDER BY outlet, day_type;

-- Q6. Jam tersibuk
SELECT
    hour,
    printf('%02d:00', hour) AS hour_label,
    COUNT(*) AS transaction_count,
    ROUND(SUM(net_sales), 2) AS net_sales,
    ROUND(AVG(CASE WHEN is_zero_value = 0 THEN total_amount END), 2) AS avg_paid_transaction_value
FROM fact_transaction
GROUP BY hour
ORDER BY hour;

-- Q7. Produk terlaris berdasarkan jumlah item
SELECT
    product_id,
    item_label,
    category,
    COUNT(*) AS units_sold,
    ROUND(SUM(net_sales), 2) AS allocated_net_sales
FROM fact_item
GROUP BY product_id, item_label, category
ORDER BY units_sold DESC
LIMIT 15;

-- Q8. Produk berdasarkan kontribusi pendapatan bersih teralokasi
SELECT
    product_id,
    item_label,
    category,
    COUNT(*) AS units_sold,
    ROUND(SUM(net_sales), 2) AS allocated_net_sales,
    ROUND(
        100.0 * SUM(net_sales) / (SELECT SUM(net_sales) FROM fact_item),
        2
    ) AS allocated_net_sales_share_pct
FROM fact_item
GROUP BY product_id, item_label, category
ORDER BY allocated_net_sales DESC
LIMIT 15;

-- Q9. Performa kategori produk
SELECT
    category,
    COUNT(*) AS units_sold,
    ROUND(SUM(net_sales), 2) AS allocated_net_sales,
    ROUND(AVG(list_price), 2) AS avg_list_price
FROM fact_item
GROUP BY category
ORDER BY allocated_net_sales DESC;

-- Q10. Metode pembayaran
SELECT
    payment_method,
    COUNT(*) AS transaction_count,
    ROUND(SUM(net_sales), 2) AS net_sales,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM fact_transaction), 2) AS transaction_share_pct,
    SUM(CASE WHEN is_zero_value = 1 THEN 1 ELSE 0 END) AS zero_value_transactions
FROM fact_transaction
GROUP BY payment_method
ORDER BY transaction_count DESC;

-- Q11. Penggunaan loyalty card (deskriptif, bukan bukti sebab-akibat)
SELECT
    use_loyalty_card,
    COUNT(*) AS transaction_count,
    SUM(CASE WHEN is_zero_value = 1 THEN 1 ELSE 0 END) AS zero_value_transactions,
    ROUND(SUM(net_sales), 2) AS net_sales,
    ROUND(AVG(CASE WHEN is_zero_value = 0 THEN total_amount END), 2) AS avg_paid_transaction_value
FROM fact_transaction
GROUP BY use_loyalty_card
ORDER BY use_loyalty_card;

-- Q12. Weekday / day-of-week pattern
SELECT
    d.weekday_num,
    d.weekday_name,
    COUNT(t.receipt_number) AS transaction_count,
    ROUND(SUM(t.net_sales), 2) AS net_sales,
    ROUND(AVG(CASE WHEN t.is_zero_value = 0 THEN t.total_amount END), 2) AS avg_paid_transaction_value
FROM dim_date d
LEFT JOIN fact_transaction t ON t.date_key = d.date_key
GROUP BY d.weekday_num, d.weekday_name
ORDER BY d.weekday_num;
