----- dashboard 2 -------
 ----- chart 1,2 - Monthly Revenue Trend &  Growth Rate Analysis ----
 create view monthly_rev_trend_and_growth_2_1 as
 WITH Monthly_Sales AS (
    SELECT
        d.Year,
        d.Month,
        d.MonthName,
        SUM(f.SalesAmount) AS Total_Revenue,
        SUM(f.Profit) AS Total_Profit
    FROM FactSales f
    JOIN DimDate d
        ON f.OrderDateKey = d.DateKey
    GROUP BY
        d.Year,
        d.Month,
        d.MonthName
),
Sales_Growth AS (
    SELECT
        Year,
        Month,
        MonthName,
        Total_Revenue,
        Total_Profit,

        LAG(Total_Revenue) OVER (
            ORDER BY Year, Month
        ) AS Previous_Month_Revenue,

        LAG(Total_Revenue, 12) OVER (
            ORDER BY Year, Month
        ) AS Previous_Year_Revenue

    FROM Monthly_Sales
)
SELECT
    Year,
    Month,
    MonthName,
    Total_Revenue,
    Total_Profit,

    ROUND(
        (Total_Revenue - Previous_Month_Revenue)
        / NULLIF(Previous_Month_Revenue, 0) * 100,
        2
    ) AS MoM_Growth_Percentage,

    ROUND(
        (Total_Revenue - Previous_Year_Revenue)
        / NULLIF(Previous_Year_Revenue, 0) * 100,
        2
    ) AS YoY_Growth_Percentage

FROM Sales_Growth
ORDER BY Year, Month;

select * from  monthly_rev_trend_and_growth_2_1;

--   chart - 2 Overall Financial Analysis --

create view Overall_Financial_Contribution as
select 
'Revenue' as Financial_Metric,
sum(SalesAmount) as Amount
from factsales

union all

select 
'TotalCost',
-sum(TotalCost) 
from factsales

union all 

select 
'TotalProfit',
sum(Profit) 
from factsales;
select * from Overall_Financial_Contribution;

-- Chart 3 Discount Impact On Profitability------------ 
create view Discount_Impact_by_Category_2_3 as 
SELECT
    f.Discount,
    p.Category,
    COUNT(f.SalesKey) AS Total_Sales_Records,
    SUM(f.SalesAmount) AS Total_Revenue,
    SUM(f.Profit) AS Total_Profit,
    ROUND(AVG(f.Profit), 2) AS Average_Profit
FROM FactSales f
join dimproduct p
on f.ProductKey = p.ProductKey
GROUP BY f.Discount,
		p.Category
ORDER BY Discount;
 select * from Discount_Impact_by_Category_2_3;

-- chart 4 Shippinhg Time by Channel ---

create view avg_shipment_days_2_4 as
WITH Shipment_Dates AS (
    SELECT
        Channel,
        STR_TO_DATE(
            CAST(OrderDateKey AS CHAR), '%Y%m%d'
        ) AS Order_Date,
        STR_TO_DATE(
            CAST(ShipDateKey AS CHAR), '%Y%m%d'
        ) AS Ship_Date
    FROM FactSales
),
Shipment_Bands AS (
    SELECT
        Channel,
        CASE
            WHEN DATEDIFF(Ship_Date, Order_Date) BETWEEN 1 AND 3
                THEN '1-3 Days'
            WHEN DATEDIFF(Ship_Date, Order_Date) BETWEEN 4 AND 7
                THEN '4-7 Days'
            ELSE '8+ Days'
        END AS Shipping_Duration_Band
    FROM Shipment_Dates
    WHERE Ship_Date >= Order_Date
),
Band_Counts AS (
    SELECT
        Channel,
        Shipping_Duration_Band,
        COUNT(*) AS Shipment_Count
    FROM Shipment_Bands
    GROUP BY Channel, Shipping_Duration_Band
)
SELECT
    Channel,
    Shipping_Duration_Band,
    Shipment_Count,
    ROUND(
        Shipment_Count * 100.0 /
        SUM(Shipment_Count) OVER (PARTITION BY Channel),
        2
    ) AS Shipment_Percentage
FROM Band_Counts
ORDER BY
    Channel,
    CASE Shipping_Duration_Band
        WHEN '1-3 Days' THEN 1
        WHEN '4-7 Days' THEN 2
        WHEN '8+ Days' THEN 3
    END;
    
    -- KPI's ----
    create view chart_2_KPIs as 
    select 
    sum(Quantity) as Total_Units_Sold,
    Round(
    sum(SalesAmount)/NULLIF(Sum(Quantity),0),2) as Average_Sellin_Price,
    count(*) as Total_Sales_Record
    from FactSales;
    