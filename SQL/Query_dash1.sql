-- check where to upload the file
SHOW VARIABLES LIKE 'secure_file_priv';

Create database project_folder;
CREATE TABLE Sales (
    OrderID VARCHAR(10) PRIMARY KEY,
    OrderDate DATE,
    ProductID VARCHAR(10),
    Category VARCHAR(50),
    CustomerID VARCHAR(10),
    Territory VARCHAR(20),
    Quantity INT,
    UnitPrice DECIMAL(10,2),
    Discount DECIMAL(5,2),
    CostPrice DECIMAL(10,2),
    Sales DECIMAL(10,2),
    Profit DECIMAL(10,2)
);
LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Sales_Dataset.csv'
INTO TABLE Sales
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

use project_folder;
select * from Sales;

CREATE TABLE DimCustomer (
    CustomerKey INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(20),
    SignupDate DATE,
    GeographyKey INT,
    LoyaltyTier VARCHAR(20),
    Gender VARCHAR(10)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimCustomer.csv'
INTO TABLE DimCustomer
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select count(*) from DimCustomer;

CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    Date DATE,
    Year INT,
    Quarter INT,
    Month INT,
    MonthName VARCHAR(20),
    Day INT,
    DayOfWeek INT,
    IsWeekend BOOLEAN,
    IsHoliday BOOLEAN
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimDate.csv'
INTO TABLE DimDate
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
select  count(*) from DimDate;

CREATE TABLE DimEmployee (
    EmployeeKey INT PRIMARY KEY,
    EmployeeName VARCHAR(100),
    HireDate DATE,
    Role VARCHAR(50),
    GeographyKey INT
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimEmployee.csv'
INTO TABLE DimEmployee
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
select * from DimEmployee;

CREATE TABLE DimGeography (
    GeographyKey INT PRIMARY KEY,
    Country VARCHAR(100),
    Region VARCHAR(100),
    City VARCHAR(100)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimGeography.csv'
INTO TABLE DimGeography
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
select * from DimGeography;

CREATE TABLE DimProduct (
    ProductKey INT PRIMARY KEY,
    ProductName VARCHAR(255),
    Category VARCHAR(100),
    SubCategory VARCHAR(100),
    Color VARCHAR(50),
    Size VARCHAR(50),
    StandardCost DECIMAL(12,2),
    ListPrice DECIMAL(12,2)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/DimProduct.csv'
INTO TABLE DimProduct
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;
select * from DimProduct;

CREATE TABLE FactSales (
    SalesKey INT PRIMARY KEY,
    OrderDateKey INT,
    ShipDateKey INT,
    ProductKey INT,
    CustomerKey INT,
    EmployeeKey INT,
    GeographyKey INT,
    Quantity INT,
    UnitPrice DECIMAL(12,2),
    Discount DECIMAL(8,2),
    SalesAmount DECIMAL(14,2),
    TotalCost DECIMAL(14,2),
    Profit DECIMAL(14,2),
    Channel VARCHAR(50),
    PaymentMethod VARCHAR(50),
    OrderPriority VARCHAR(50)
);

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/FactSales.csv'
INTO TABLE FactSales
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select count(*) from Sales
union all
select count(*) from DimCustomer union all
select count(*) from dimdate union all
select count(*) from dimgeography union all
select count(*) from dimemployee union all
select count(*) from dimproduct union all
select count(*) from FactSales;

DESC FactSales;
DESC Sales;


SELECT 'ProductKey' AS ColumnName, COUNT(*) AS InvalidRecords
FROM FactSales f
LEFT JOIN DimProduct p ON f.ProductKey = p.ProductKey
WHERE p.ProductKey IS NULL

UNION ALL

SELECT 'CustomerKey', COUNT(*)
FROM FactSales f
LEFT JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
WHERE c.CustomerKey IS NULL

UNION ALL

SELECT 'EmployeeKey', COUNT(*)
FROM FactSales f
LEFT JOIN DimEmployee e ON f.EmployeeKey = e.EmployeeKey
WHERE e.EmployeeKey IS NULL

UNION ALL

SELECT 'GeographyKey', COUNT(*)
FROM FactSales f
LEFT JOIN DimGeography g ON f.GeographyKey = g.GeographyKey
WHERE g.GeographyKey IS NULL

UNION ALL

SELECT 'OrderDateKey', COUNT(*)
FROM FactSales f
LEFT JOIN DimDate d ON f.OrderDateKey = d.DateKey
WHERE d.DateKey IS NULL

UNION ALL

SELECT 'OrderDateKey', COUNT(*)
FROM FactSales f
LEFT JOIN DimDate d ON f.OrderDateKey = d.DateKey
WHERE d.DateKey IS NULL;

select count(*) from FactSales
where ShipDateKey is NULL; 

select f.ShipDateKey,count(*) AS invalid_Records
from FactSales f 
LEFT JOIN DimDate d
on f.ShipDateKey = d.DateKey
where f.ShipDateKey is not null and d.DateKey is null
group by f.ShipDateKey;

select 
min(Datekey),
max(Datekey),
count(*) from DimDate;

select count(*) from DimDate 
where year(Datekey)=2025;

----------------- dashboard 1     product & geograpical perfomance analysis -------------------------

-- Chart - 1 sales & profit by category --

 create view sales_profit_by_category_1_1 as  
 select p.Category, count(*) as TotalTransaction,sum(f.Quantity) as TotalUnitSold,
 sum(f.SalesAmount) as TotalRevenue, sum(f.Profit) as TotalProfit
 from FactSales f 
 join DimProduct p 
 on f.ProductKey = p.ProductKey
 group by p.Category 
 order by TotalRevenue DESC;
   select * from sales_profit_by_category_1_1;
  
   
-------- Chart - 2 products by revenue -----------

create view products_by_revenue_1_2  as 
select p.ProductKey, p.SubCategory, p.Category,
sum(f.SalesAmount) as Total_Revenue, sum(f.Profit) as Total_Profit
from  FactSales F 
join DimProduct p
on f.ProductKey = p.ProductKey
group by p.ProductKey,p.SubCategory,p.Category ;
select * from products_by_revenue_1_2_1;

CREATE VIEW  products_by_revenue_1_2_1 as 
select * from products_by_revenue_1_2
order by Total_Revenue DESC
limit 10;

-------- Chart 3 - Top 2 Products by country -------
create view Top_Products_1_3  as 
SELECT
    Country,
    SubCategory,
    ProductName,
    Total_Quantity,
    Total_Revenue,
    Total_Profit,

    DENSE_RANK() OVER (
        PARTITION BY Country
        ORDER BY Total_Quantity DESC
    ) AS Quantity_Rank,

    DENSE_RANK() OVER (
        PARTITION BY Country
        ORDER BY Total_Profit DESC
    ) AS Profit_Rank

FROM (
    SELECT
        g.Country,
        p.ProductKey,
        p.ProductName,
        p.SubCategory,
        SUM(f.Quantity) AS Total_Quantity,
        SUM(f.SalesAmount) AS Total_Revenue,
        SUM(f.Profit) AS Total_Profit
    FROM FactSales f
    JOIN DimGeography g
        ON f.GeographyKey = g.GeographyKey
    JOIN DimProduct p
        ON f.ProductKey = p.ProductKey
    GROUP BY
        g.Country,
        p.ProductKey,
        p.ProductName,
        p.SubCategory
) AS country_summary;

----- Chart 3.1 ------
create view Top_Products_1_3_1 as 
select * from Top_Products_1_3
where Quantity_Rank <= 2
order by Country, Quantity_Rank;
-----  chart 3.2 ------
create view Top_Products_1_3_2 as 
select * from Top_Products_1_3
where Profit_Rank <= 2
order by Country, Quantity_Rank,Profit_Rank;

-------- chart 4 Region wise Sales --------
create view  Region_wise_Sales_1_4 as
select g.Country , g.Region, p.Category,
sum(f.Quantity) as Total_Quantity ,
sum(f.SalesAmount) as Total_Revenue,
sum(f.Profit) as Total_Profit 
from FactSales f
join DimGeography g
on f.GeographyKey = g.GeographyKey
join DimProduct p
on f.ProductKey = p.ProductKey
group by g.Country, p.Category,g.Region;

create view Region_wise_Sales_1_4_2 as
select * from( 
select *,
row_number() over( 
partition by Country,Region
order by Total_Revenue DESC)
 AS rn from Region_wise_Sales_1_4) t
where rn = 1
order by  Country,Region;

-------- KPIs -------
-- 1 - Total_Revenue --
select sum( SalesAmount) as Total_Revenue from FactSales;

-- 2 - Profit_Margin --
select round(
sum(f.Profit) / sum(f.SalesAmount)*100,2) as Profit_Margin
from FactSales f;

-- 3 - Countries_Served -----
select count(distinct Country) as Countries_Served
from DimGeography; 



