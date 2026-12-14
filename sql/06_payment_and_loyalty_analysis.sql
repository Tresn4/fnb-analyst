-- F&B Business Performance Analysis | SQLite
-- Catatan: net_sales item merupakan alokasi analitis dari harga daftar, bukan revenue per item yang dicatat langsung POS.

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
