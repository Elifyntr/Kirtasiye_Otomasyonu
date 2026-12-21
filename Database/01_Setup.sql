IF DB_ID('KirtasiyeDB') IS NULL
    CREATE DATABASE KirtasiyeDB;
GO

USE KirtasiyeDB;
GO

-- 1. Kategoriler
CREATE TABLE Table_Categories (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_name NVARCHAR(80) NOT NULL UNIQUE
);

-- 2. Urunler
CREATE TABLE Table_Products (
    product_id INT IDENTITY(1,1) PRIMARY KEY,
    category_id INT NOT NULL,
    product_name NVARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    stock_qty INT NOT NULL DEFAULT 0 CHECK (stock_qty >= 0),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (category_id) REFERENCES Table_Categories(category_id)
);

-- 3. Musteriler
CREATE TABLE Table_Customers (
    customer_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    phone NVARCHAR(20) NOT NULL,
    email NVARCHAR(80) NOT NULL UNIQUE
);

-- 4. Satislar
CREATE TABLE Table_Sales (
    sale_id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT NOT NULL,
    customer_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    total_price DECIMAL(10,2) NOT NULL DEFAULT 0,
    sale_date DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Sales_Products FOREIGN KEY (product_id) REFERENCES Table_Products(product_id),
    CONSTRAINT FK_Sales_Customers FOREIGN KEY (customer_id) REFERENCES Table_Customers(customer_id)
);
GO

-- Indexler
CREATE NONCLUSTERED INDEX IX_Products_CategoryId ON Table_Products(category_id);
CREATE NONCLUSTERED INDEX IX_Sales_CustomerId ON Table_Sales(customer_id);
CREATE NONCLUSTERED INDEX IX_Sales_ProductId ON Table_Sales(product_id);
GO

-- Trigger: Satis eklenince stok dus
CREATE TRIGGER trg_Sales_AfterInsert
ON Table_Sales
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE p
    SET p.stock_qty = p.stock_qty - i.quantity
    FROM Table_Products p
    INNER JOIN inserted i ON p.product_id = i.product_id;
END;
GO

-- Stored Procedure: Ekle (CRUD - C)
CREATE PROCEDURE sp_insert_Table_Sales
    @product_id INT,
    @customer_id INT,
    @quantity INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @price DECIMAL(10,2);
    DECLARE @stock INT;

    SELECT @price = unit_price, @stock = stock_qty
    FROM Table_Products
    WHERE product_id = @product_id;

    IF @stock < @quantity
    BEGIN
        RAISERROR('Yetersiz stok!', 16, 1);
        RETURN;
    END

    INSERT INTO Table_Sales (product_id, customer_id, quantity, total_price)
    VALUES (@product_id, @customer_id, @quantity, @price * @quantity);
END;
GO

-- Stored Procedure: Listele (CRUD - R)
CREATE PROCEDURE sp_select_Table_Sales
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        s.sale_id,
        s.product_id,
        p.product_name,
        c.category_name,
        s.customer_id,
        cu.full_name AS customer_name,
        s.quantity,
        s.total_price,
        s.sale_date
    FROM Table_Sales s
    INNER JOIN Table_Products p ON s.product_id = p.product_id
    INNER JOIN Table_Categories c ON p.category_id = c.category_id
    INNER JOIN Table_Customers cu ON s.customer_id = cu.customer_id
    ORDER BY s.sale_id DESC;
END;
GO

-- Stored Procedure: Guncelle (CRUD - U)
CREATE PROCEDURE sp_update_Table_Sales
    @sale_id INT,
    @quantity INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @old_qty INT;
    DECLARE @product_id INT;
    DECLARE @price DECIMAL(10,2);

    SELECT @old_qty = quantity, @product_id = product_id
    FROM Table_Sales
    WHERE sale_id = @sale_id;

    SELECT @price = unit_price FROM Table_Products WHERE product_id = @product_id;

    -- Eski satisi stoga iade et, yenisini dus
    UPDATE Table_Products SET stock_qty = stock_qty + @old_qty WHERE product_id = @product_id;
    UPDATE Table_Products SET stock_qty = stock_qty - @quantity WHERE product_id = @product_id;

    UPDATE Table_Sales
    SET quantity = @quantity,
        total_price = @price * @quantity
    WHERE sale_id = @sale_id;
END;
GO

-- Stored Procedure: Sil (CRUD - D)
CREATE PROCEDURE sp_delete_Table_Sales
    @sale_id INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @old_qty INT;
    DECLARE @product_id INT;

    SELECT @old_qty = quantity, @product_id = product_id
    FROM Table_Sales
    WHERE sale_id = @sale_id;

    DELETE FROM Table_Sales WHERE sale_id = @sale_id;

    UPDATE Table_Products
    SET stock_qty = stock_qty + @old_qty
    WHERE product_id = @product_id;
END;
GO

-- Ornek veriler
INSERT INTO Table_Categories (category_name) VALUES
(N'Defter'), (N'Kalem'), (N'Canta');

INSERT INTO Table_Products (category_id, product_name, unit_price, stock_qty) VALUES
(1, N'Cizgili Defter 120 Yaprak', 95, 40),
(2, N'Mavi Tukenmez Kalem', 25, 100),
(3, N'Okul Cantasi', 850, 15);

INSERT INTO Table_Customers (full_name, phone, email) VALUES
(N'Ayse Yilmaz', '05320000001', 'ayse@kirtasiye.com'),
(N'Mehmet Demir', '05320000002', 'mehmet@kirtasiye.com');

EXEC sp_insert_Table_Sales @product_id = 1, @customer_id = 1, @quantity = 2;
GO