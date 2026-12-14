-- F&B Business Performance Analysis | SQLite
-- Catatan: net_sales item merupakan alokasi analitis dari harga daftar, bukan revenue per item yang dicatat langsung POS.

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
