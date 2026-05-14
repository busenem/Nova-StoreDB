/*
PROJE: NovaStore E-Ticaret Veri Yönetim Sistemi
YAZAN: Buse Senem İpekel
AÇIKLAMA: Software Persona Staj Programı - NovaStore Projesi
========================================================================================================
*/

--[Veri Tabanı: NovaStoreDB]
-- NovaStorageDB veri tabanı müşteri, sipariş, kategori, ürün ve sipariş detayları verilerini barındıran ilişkisel veri tabanı.
USE master; 
GO

CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB; 

-- Eğer tablolar varsa tersten silinir.
DROP TABLE IF EXISTS OrderDetails;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Categories;
GO


-- 1. TABLO TANIMLAMALARI (DDL)
-- ==========================================================
-- Bu bölümde veri tabanı şeması, tablolar ve ilişkisel 
-- kısıtlamalar (PK, FK, Unique) tanımlanmaktadır.


-- Ürün kategorilerini tutan tablo. 
CREATE TABLE Categories 
(
	CategoryID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	CategoryName NVARCHAR(50) NOT NULL
);


-- Ürün verilerini tutan tablo. CategoryID alanı Categories tablosunda bulunan CategoryID değerlerini referans alır. (FOREIGN KEY)
CREATE TABLE Products
(
	ProductID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	ProductName NVARCHAR(100) NOT NULL,
	Price DECIMAL(10,2) NOT NULL,
	Stock INT DEFAULT 0,
	CategoryID INT NOT NULL, -- Parent: Categories

	CONSTRAINT FK_Products_Categories
	FOREIGN KEY (CategoryID)
	REFERENCES Categories(CategoryID)
);


-- Müşteri bilgilerini tutan tablo. Email UNIQUE kısıtlaması ile mükerrer kayıt önlenmiştir.
CREATE TABLE Customers
(
	CustomerID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	FullName NVARCHAR(50) NOT NULL,
	City NVARCHAR(20),
	Email NVARCHAR(100) NOT NULL UNIQUE
);



-- Sipariş bilgilerini tutan tablo. OrderDate Alanı boş bırakılırsa varsayılan olarak mevcut tarihi uygular.
-- CustomerID alanı Customers tablosunda bulunan CustomerID değerlerini referans alır. (FOREIGN KEY)
CREATE TABLE Orders
(
	OrderID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	CustomerID INT NOT NULL, -- Parent: Customers
	OrderDate DATETIME DEFAULT GETDATE(),
	TotalAmount DECIMAL(10,2) NOT NULL,
	
	CONSTRAINT FK_Orders_Customers 
	FOREIGN KEY (CustomerID) 
	REFERENCES Customers(CustomerID)
);

-- Sipariş detaylarının verilerini tutan tablo.
-- OrderID alanı Orders tablosunda bulunan OrderID değerlerini referans alır. (FOREIGN KEY)
-- ProductID alanı Products tablosunda bulunan ProductID değerlerini referans alır. (FOREIGN KEY)
-- Siparişler ve Ürünler arasındaki Many-to-Many ilişkiyi çözen ara tablo (Bridge Table).
CREATE TABLE OrderDetails
(
	DetailID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	OrderID INT NOT NULL,  
	ProductID INT NOT NULL, 
	Quantity INT NOT NULL,

	CONSTRAINT FK_OrderDetails_Orders
	FOREIGN KEY (OrderID)
	REFERENCES Orders(OrderID),

	CONSTRAINT FK_OrderDetails_Products
	FOREIGN KEY (ProductID)
	REFERENCES Products(ProductID)
);


-- 2. VERİ GİRİŞİ (DML)
-- ==========================================================
-- Mevcut envanter, müşteri ve sipariş verilerinin 
-- tablolara aktarıldığı bölümdür.
-- Mevcut ürünleri içerisinde barındıran kategoriler.
INSERT INTO Categories(CategoryName)
VALUES ('Elektronik'),('Moda & Giyim'),('Ev & Yaşam'),('Kişisel Bakım & Kozmetik'),('Hobi & Oyuncak');


-- Mevcut envanter listesi. CategoryID değerleri Categories tablosundaki tanımlarla eşleşmelidir.
INSERT INTO Products(ProductName, Price, Stock, CategoryID)
VALUES 
	-- Kategori: Elektronik (ID: 1)
	('Nebula X Kablosuz Kulaklık', 2499.00, 18, 1),
	('Voltix RGB Mekanik Klavye', 3150.00, 9, 1),
	('AeroView 24 Inc Monitör', 5899.00, 6, 1),
	-- Kategori: Giyim (ID: 2)
	('UrbanFlex Oversize Hoodie', 1249.00, 25, 2),
	('LunaFit Spor Tayt', 799.00, 31, 2),
	('Nova Denim Ceket', 1899.00, 12, 2),
	-- Kategori: Ev & Yaşam (ID: 3)
	('CozyHome Aromaterapi Mum', 349.00, 40, 3),
	('AquaSteel Termos 750ml', 689.00, 14, 3),
	('Lumina LED Masa Lambası', 1099.00, 20, 3),
	-- Kategori: Kozmetik (ID: 4)
	('Velvet Touch Mat Ruj', 429.00, 50, 4),
	('PureSkin Hyaluronik Serum', 899.00, 17, 4),
	('Bloom Essence Parfüm', 2199.00, 8, 4),
	-- Kategori: Spor & Outdoor (ID: 5)
	('PeakRun Akıllı Bileklik', 1749.00, 22, 5),
	('StormGrip Yoga Matı', 599.00, 35, 5),
	('TrailMaster Kamp Çantası', 2850.00, 11, 5);

-- [Veri Girişi: Customers]
-- Müşteri portföy verileri. Email sütunu Unique kısıtlamasına uygundur.
INSERT INTO Customers(FullName, City, Email)
VALUES 
('Melek Ekin', 'İstanbul', 'melek.ekin@email.com'),
('Selin Er', 'Ankara', 'selin.er@email.com'),
('Mert Kaya', 'İzmir', 'mert.kaya@email.com'),
('Zeynep Berber', 'Bursa', 'zeynep.berber@email.com'),
('Burak Çuğ', 'Antalya', 'burak.cug@email.com'),
('Ela Yıldız', 'Eskişehir', 'ela.yildiz@email.com');

-- [Veri Girişi: Orders]
-- Sipariş bilgileri. CustomerID, Customers tablosundaki PK değerlerini referans alır.
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount)
VALUES
    (1, '2026-03-02 11:20:00', 2499.00), -- Melek Ekin: Kablosuz kulaklık aldı
	(2, '2026-03-04 15:45:00', 3150.00), -- Selin Er: Mekanik klavye aldı
	(3, '2026-03-06 13:10:00', 3148.00), -- Mert Kaya: Hoodie ve tayt aldı
	(4, '2026-03-08 17:30:00', 689.00),  -- Zeynep Berber: Termos aldı
	(5, '2026-03-11 10:00:00', 2199.00), -- Burak Çuğ: Parfüm aldı
	(6, '2026-03-13 19:20:00', 2850.00), -- Ela Yıldız: Kamp çantası aldı
	(1, '2026-03-16 12:40:00', 5899.00), -- Melek Ekin: Monitör aldı (2. siparişi)
	(2, '2026-03-18 16:15:00', 429.00),  -- Selin Er: Mat ruj aldı (2. siparişi)
	(3, '2026-03-22 09:50:00', 1099.00), -- Mert Kaya: Masa lambası aldı (2. siparişi)
	(4, '2026-03-25 20:10:00', 1749.00); -- Zeynep Berber: Akıllı bileklik aldı (2. siparişi)

-- [Veri Girişi: OrderDetails]
-- Sipariş detay bilgileri. OrderID ve ProductID değerleri, Orders ve Products tablolarından referans alır.
INSERT INTO OrderDetails (OrderID, ProductID, Quantity)
VALUES
	(1, 1, 1), -- 1. Sipariş: 1 adet Nebula X Kablosuz Kulaklık
	(2, 2, 1), -- 2. Sipariş: 1 adet Voltix RGB Mekanik Klavye
	(3, 4, 1), -- 3. Sipariş: 1 adet UrbanFlex Oversize Hoodie
	(3, 5, 1), -- 3. Sipariş: 1 adet LunaFit Spor Tayt (Mert iki ürünü tek siparişte aldı)
	(4, 8, 1), -- 4. Sipariş: 1 adet AquaSteel Termos
	(5, 12, 1), -- 5. Sipariş: 1 adet Bloom Essence Parfüm
	(6, 15, 1), -- 6. Sipariş: 1 adet TrailMaster Kamp Çantası
	(7, 3, 1), -- 7. Sipariş: 1 adet AeroView Monitör
	(8, 10, 1), -- 8. Sipariş: 1 adet Velvet Touch Mat Ruj
	(9, 9, 1), -- 9. Sipariş: 1 adet Lumina LED Masa Lambası
	(10, 13, 1); -- 10. Sipariş: 1 adet PeakRun Akıllı Bileklik

-- ==========================================================
-- 3. VERİ SORGULAMA VE ANALİZ (DQL - Data Query Language)
-- ==========================================================
-- İş ihtiyaçlarına yönelik raporlar, filtreleme işlemleri 
-- ve istatistiksel hesaplamalar bu bölümde yer alır.

-- [Analiz: Kritik Stok Takibi]
-- Stok miktarı 20 adetin altına düşen ürünleri, en az stoğu olandan başlayarak listelenir.
SELECT 
	ProductName AS [Ürün İsimleri], 
	Stock AS [Stok Sayısı]
FROM Products 
WHERE Stock < 20
ORDER BY Stock DESC;

-- [Rapor: Genel Sipariş Listesi]
-- Müşterilerin sipariş tarihleri; müşteri adı-soyadı, şehir, toplam tutar bilgisiyle listelenir.
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim], 
	c.City AS [Şehir], 
	o.OrderDate AS [Sipariş Tarihi], 
	o.TotalAmount AS [Sipariş Ücreti]
FROM Customers AS c
INNER JOIN Orders AS o
	ON c.CustomerID = o.CustomerID;

-- [Analiz: Müşteri Satın Alım Geçmişi]
-- Müşteri bazlı olarak; satın alınan ürünler, fiyat ve kategori bilgileri listelenir.
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim],
	p.ProductName AS [Ürün İsmi],
	p.Price AS [Ürün Ücreti],
	ct.CategoryName AS [Ürün Kategorisi]
FROM Customers AS c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID
INNER JOIN Categories ct ON p.CategoryID = ct.CategoryID
WHERE c.FullName = 'Mert Kaya';

-- [İstatistik: Kategori Bazlı Ürün Dağılımı]
-- Kategori bazlı olarak, hangi kategoride ne kadar ürün bulunduğu listelenir. (Ürün stoğu bulunmayan kategoriler dahil.)
SELECT 
	c.CategoryName AS [Kategori İsmi],
	COUNT(p.ProductID) AS [Ürün Sayısı]
FROM Categories c
LEFT JOIN Products p ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName;

-- [Rapor: Müşteri Ciro Analizi]
-- Müşterilerin toplam satın alım ücretleri hesaplanır ve azalan sıra ile listelenir.
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim],
	c.City AS [Şehir],
	SUM(o.TotalAmount) AS [Ciro]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName, c.City
ORDER BY SUM(o.TotalAmount) DESC;

-- [Analiz: Sipariş Yaşı]
-- Siparişlerin üzerinden geçen gün sayısını hesaplayarak bekleyen işlemlerin takibi sağlanarak listelenir.
SELECT 
	o.OrderID AS [Sipariş ID],
	c.FullName AS [Müşteri İsim-Soyisim],
	o.OrderDate AS [Sipariş Tarihi],
	DATEDIFF(DAY, o.OrderDate, GETDATE()) AS [Geçen Gün Sayısı]
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
ORDER BY [Geçen Gün Sayısı] DESC;

-- ==========================================================
-- 4. GELİŞMİŞ OBJELER VE SİSTEM YÖNETİMİ
-- ==========================================================
-- View (Sanal Tablolar) tanımlamaları ve veri tabanı 
-- güvenlik (Backup) işlemleri burada bulunur.

-- [Sanal Tablo: Sipariş Özet]
-- Hedef: 4 farklı tablodaki ilişkisel veriyi (Müşteri, Sipariş, Ürün) tek bir tablo gibi sunulmasını sağlar.
-- Kullanım Amacı: Rpoarlama süreçlerinde kod tekrarını önlemek ve veri erişimini hızlandırmak.
CREATE VIEW vw_SiparisOzet AS
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim],
	o.OrderDate AS [Sipariş Tarihi], 
	p.ProductName AS [Ürün İsmi],
	od.Quantity AS [Ürün Sayısı]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID;

-- [Sistem: Veri tabanı Tam Yedekleme (Full Backup)]
-- Hedef: Olası veri kayıplarına karşı tüm veri tabanını fiziksel bir dosyaya yedekler.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\Backup\NovaStorageDB_Yedek.bak'
WITH FORMAT; -- Mevcut yedek dosyasını sıfırlayarak en güncel halini yazar.
