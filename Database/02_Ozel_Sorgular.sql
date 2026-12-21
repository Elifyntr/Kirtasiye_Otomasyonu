USE KirtasiyeDB;
GO

-- 1. En pahali urun
SELECT TOP 1 product_name, unit_price, stock_qty
FROM Table_Products
ORDER BY unit_price DESC;

-- 2. En cok harcama yapan musteri
SELECT TOP 1
    cu.full_name,
    COUNT(s.sale_id) AS islem_sayisi,
    SUM(s.total_price) AS toplam_harcama
FROM Table_Customers cu
INNER JOIN Table_Sales s ON cu.customer_id = s.customer_id
GROUP BY cu.full_name
ORDER BY toplam_harcama DESC;

-- 3. Kategori bazli urun ve stok ozeti
SELECT
    c.category_name,
    COUNT(p.product_id) AS urun_cesidi,
    SUM(p.stock_qty) AS toplam_stok
FROM Table_Categories c
LEFT JOIN Table_Products p ON c.category_id = p.category_id
GROUP BY c.category_name;