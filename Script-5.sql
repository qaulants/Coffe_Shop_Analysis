-- 1. Data Understanding

-- check seluruh isi tabel
select * from coffee_shop_sales_revenue cssr;

-- Menghitung jumlah total baris data
select COUNT(*) from coffee_shop_sales_revenue cssr;

-- Memeriksa apakah terdapat nilai kosong atau nilai tidak valid 
SELECT
    COUNT(*) AS total_rows,
    COUNT(transaction_id) AS transaction_id_not_null,
    COUNT(transaction_date) AS transaction_date_not_null,
    COUNT(transaction_time) AS transaction_time_not_null,
    COUNT(transaction_qty) AS transaction_qty_not_null,
    COUNT(store_id) AS store_id_not_null,
    COUNT(store_location) AS store_location_not_null,
    COUNT(product_id) AS product_id_not_null,
    COUNT(unit_price) AS unit_price_not_null,
    COUNT(product_category) AS product_category_not_null,
    COUNT(product_type) AS product_type_not_null,
    COUNT(product_detail) AS product_detail_not_null
FROM coffee_shop_sales_revenue;

SELECT
    COUNT(*) AS invalid_rows
FROM coffee_shop_sales_revenue
WHERE transaction_qty <= 0
   OR unit_price <= 0;

SELECT COUNT(*) 
FROM coffee_shop_sales_revenue
WHERE product_category = ''
   OR product_type = ''
   OR store_location = '';

-- Memeriksa rentang nilai seperti harga atau quantity
SELECT
'coffee_shop_sales_revenue' as table_name,
MIN(cssr.unit_price ) as min_unit_price,
MAX(cssr.unit_price ) as max_unit_price,
MAX(cssr.unit_price) - MIN(cssr.unit_price) as unit_price_rage,
COUNT(DISTINCT cssr.unit_price) as unique_price
FROM coffee_shop_sales_revenue cssr;

SELECT
'coffee_shop_sales_revenue' as table_name,
MIN(cssr.transaction_qty) as min_utransaction_qty,
MAX(cssr.transaction_qty) as max_utransaction_qty,
MAX(cssr.transaction_qty ) - MIN(cssr.transaction_qty ) as transaction_qty_rage,
COUNT(DISTINCT cssr.transaction_qty ) as unique_trans_qty
FROM coffee_shop_sales_revenue cssr;

-- Cek kemungkinan outlier harga tinggi
SELECT *
FROM coffee_shop_sales_revenue
WHERE unit_price >= 40;


-- 2. Analisis Dasar Menggunakan SQL

-- Produk apa yang memiliki jumlah penjualan terbanyak.
select
	cssr.product_id,
	cssr.product_category, 
	cssr.product_detail,
	SUM(cssr.transaction_qty ) as total_qty_sold
from coffee_shop_sales_revenue cssr 
group by cssr.product_id, cssr.product_category , cssr.product_detail 
order by total_qty_sold desc limit 1;

-- Total pendapatan harian pada periode data.


-- Kategori produk mana yang menghasilkan pendapatan tertinggi.
select 
	cssr.product_category,
	SUM(cssr.unit_price ) as total_unit_price
from coffee_shop_sales_revenue cssr
group by cssr.product_category 
order by total_unit_price  desc limit 1;

-- Rata-rata transaksi per hari.
select 
	cssr.transaction_date,
	COUNT(cssr.transaction_id) as total_transaction 
from coffee_shop_sales_revenue cssr
group by cssr.transaction_date;

SELECT 
	AVG(daily.total_transaction) as avg_transaction,
	MIN(daily.total_transaction) as min_transaction,
	MAX(daily.total_transaction) as max_transaction
FROM (
	SELECT 
		cssr.transaction_date,
		COUNT(cssr.transaction_id) as total_transaction 
	FROM coffee_shop_sales_revenue cssr
	group by  cssr.transaction_date
)daily;

-- Pola jam penjualan (jam berapa penjualan paling tinggi)
-- Berdasarkan jumlah transaksi
SELECT
    HOUR(transaction_time) AS hour,
    COUNT(DISTINCT transaction_id) AS total_transaction
FROM coffee_shop_sales_revenue
GROUP BY `hour` 
ORDER BY total_transaction desc limit 5;
-- Berdasarkan jumlah item terjual
select 
	HOUR(transaction_time) as hour,
	SUM(cssr.transaction_qty) as total_qty
from coffee_shop_sales_revenue cssr 
group by hour
order by total_qty desc limit 5;

-- Tren penjualan berdasarkan hari dalam seminggu
-- jumlah tansaksi per hari
select 
	DAYNAME(transaction_date) as day_name,
	COUNT(distinct cssr.transaction_id ) as total_transaction
from coffee_shop_sales_revenue cssr
group by day_name 
order by total_transaction desc;
-- berdasarkan jumlah item terjual
select 
	DAYNAME(transaction_date) as day_name,
	SUM(transaction_qty) as total_qty
from coffee_shop_sales_revenue cssr 
group by day_name 
order by total_qty DESC;

-- 3. Analisis Pengelompokan Data
-- Menampilkan hari dengan jumlah transaksi lebih dari nilai tertentu
-- 5 hari teratas yang memiliki lebih dari 1000 transaksi 
select 
	cssr.transaction_date,
	DAYNAME(cssr.transaction_date ),
	COUNT(distinct cssr.transaction_id ) as total_transaction
from coffee_shop_sales_revenue cssr 
group by cssr.transaction_date 
having COUNT(distinct cssr.transaction_id ) > 1000
order by total_transaction desc limit 5;

-- Menampilkan produk dengan total penjualan (revenue) melebihi jumlah tertentu
select 
	cssr.product_id,
	cssr.product_detail, 
	SUM(cssr.transaction_qty * cssr.unit_price) as total_revenue
from coffee_shop_sales_revenue cssr 
group by cssr.product_id, cssr.product_detail 
having SUM(cssr.transaction_qty * cssr.unit_price ) > 10000
order by total_revenue desc limit 5;

-- kategori produk dengan total penjualan besar
SELECT 
    product_category,
    SUM(transaction_qty) AS total_qty_sold
FROM coffee_shop_sales_revenue
GROUP BY product_category
HAVING SUM(transaction_qty) > 1000
ORDER BY total_qty_sold DESC;

