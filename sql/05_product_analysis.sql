-- F&B Business Performance Analysis | SQLite
-- Catatan: net_sales item merupakan alokasi analitis dari harga daftar, bukan revenue per item yang dicatat langsung POS.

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
