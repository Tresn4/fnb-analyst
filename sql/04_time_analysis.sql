-- F&B Business Performance Analysis | SQLite
-- Catatan: net_sales item merupakan alokasi analitis dari harga daftar, bukan revenue per item yang dicatat langsung POS.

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
