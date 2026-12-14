-- F&B Business Performance Analysis | SQLite
-- Catatan: net_sales item merupakan alokasi analitis dari harga daftar, bukan revenue per item yang dicatat langsung POS.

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
