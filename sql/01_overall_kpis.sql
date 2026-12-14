-- F&B Business Performance Analysis | SQLite
-- Catatan: net_sales item merupakan alokasi analitis dari harga daftar, bukan revenue per item yang dicatat langsung POS.

-- Q1. KPI keseluruhan
SELECT
    COUNT(*) AS transaction_count,
    SUM(CASE WHEN is_zero_value = 0 THEN 1 ELSE 0 END) AS paid_transaction_count,
    SUM(CASE WHEN is_zero_value = 1 THEN 1 ELSE 0 END) AS zero_value_transaction_count,
    ROUND(SUM(net_sales), 2) AS total_net_sales,
    ROUND(AVG(CASE WHEN is_zero_value = 0 THEN total_amount END), 2) AS avg_paid_transaction_value,
    ROUND(AVG(CASE WHEN is_zero_value = 0 THEN net_sales END), 2) AS avg_paid_net_sales
FROM fact_transaction;
