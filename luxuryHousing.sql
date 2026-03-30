CREATE DATABASE IF NOT EXISTS luxury_housing_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE luxury_housing_db;

CREATE TABLE housing_sales (

    -- Primary Key
    id                    INT AUTO_INCREMENT PRIMARY KEY,

    -- Property Identifiers
    Property_ID           VARCHAR(20),
    Micro_Market          VARCHAR(100),
    Project_Name          VARCHAR(100),
    Developer_Name        VARCHAR(100),

    -- Property Details
    Unit_Size_Sqft        FLOAT,
    Configuration         VARCHAR(20),
    Possession_Status     VARCHAR(50),

    -- Pricing
    Ticket_Price_Cr       DECIMAL(10, 4),
    Price_per_Sqft        DECIMAL(12, 2),
    Price_Tier            VARCHAR(30),

    -- Transaction Info
    Transaction_Type      VARCHAR(20),
    Sales_Channel         VARCHAR(50),
    Purchase_Quarter      VARCHAR(20),
    Quarter_Number        INT,
    Fiscal_Year           SMALLINT,

    -- Buyer Info
    Buyer_Type            VARCHAR(50),
    NRI_Buyer             VARCHAR(5),
    Buyer_Comments        TEXT,

    -- Scores
    Connectivity_Score    DECIMAL(5, 2),
    Amenity_Score         DECIMAL(5, 2),
    Locality_Infra_Score  DECIMAL(5, 2),
    Avg_Traffic_Time_Min  INT,

    -- Engineered Features
    Booking_Flag          TINYINT(1)  DEFAULT 0,
    Amenity_Tier          VARCHAR(20),

    -- Indexes
    INDEX idx_property_id   (Property_ID),
    INDEX idx_micro_market  (Micro_Market),
    INDEX idx_developer     (Developer_Name),
    INDEX idx_booking_flag  (Booking_Flag),
    INDEX idx_quarter       (Purchase_Quarter),
    INDEX idx_fiscal_year   (Fiscal_Year),
    INDEX idx_price_tier    (Price_Tier)
);

DESCRIBE housing_sales;

USE luxury_housing_db;

-- Total row count
SELECT COUNT(*) AS total_records
FROM housing_sales;

-- Possession status breakdown
SELECT
    Possession_Status,
    COUNT(*)                                            AS total_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 2)  AS percentage
FROM housing_sales
GROUP BY Possession_Status
ORDER BY total_count DESC;

-- Average ticket price per builder (Developer_Name)
SELECT
    Developer_Name,
    COUNT(*)                           AS total_projects,
    ROUND(AVG(Ticket_Price_Cr), 2)     AS avg_price_cr,
    ROUND(MIN(Ticket_Price_Cr), 2)     AS min_price_cr,
    ROUND(MAX(Ticket_Price_Cr), 2)     AS max_price_cr,
    ROUND(SUM(Ticket_Price_Cr), 2)     AS total_revenue_cr
FROM housing_sales
GROUP BY Developer_Name
ORDER BY avg_price_cr DESC;

-- Avg price by possession status
SELECT
    Possession_Status,
    COUNT(*)                           AS total_listings,
    ROUND(AVG(Ticket_Price_Cr), 2)     AS avg_price_cr,
    ROUND(MIN(Ticket_Price_Cr), 2)     AS min_price_cr,
    ROUND(MAX(Ticket_Price_Cr), 2)     AS max_price_cr,
    ROUND(AVG(Amenity_Score), 2)       AS avg_amenity_score
FROM housing_sales
GROUP BY Possession_Status
ORDER BY avg_price_cr DESC;


-- Which builders dominate each possession status
SELECT
    Developer_Name,
    Possession_Status,
    COUNT(*)                           AS total_count,
    ROUND(AVG(Ticket_Price_Cr), 2)     AS avg_price_cr,
    ROUND(SUM(Ticket_Price_Cr), 2)     AS total_revenue_cr
FROM housing_sales
GROUP BY Developer_Name, Possession_Status
ORDER BY Developer_Name, total_count DESC;

-- Which areas have most ready to move properties
SELECT
    Micro_Market,
    Possession_Status,
    COUNT(*)                                            AS total_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER
          (PARTITION BY Micro_Market), 2)               AS pct_within_market
FROM housing_sales
GROUP BY Micro_Market, Possession_Status
ORDER BY Micro_Market, total_count DESC;


-- Master KPI for Power BI dashboard
SELECT
    COUNT(*)                                AS total_listings,
    COUNT(DISTINCT Developer_Name)          AS total_builders,
    COUNT(DISTINCT Micro_Market)            AS total_markets,
    ROUND(AVG(Ticket_Price_Cr), 2)          AS avg_price_cr,
    ROUND(MIN(Ticket_Price_Cr), 2)          AS min_price_cr,
    ROUND(MAX(Ticket_Price_Cr), 2)          AS max_price_cr,
    ROUND(AVG(Amenity_Score), 2)            AS avg_amenity_score,
    ROUND(AVG(Unit_Size_Sqft), 2)           AS avg_unit_sqft,
    SUM(CASE WHEN Possession_Status
        = 'Ready To Move' THEN 1 ELSE 0 END) AS ready_to_move_count,
    SUM(CASE WHEN Possession_Status
        = 'Launch'        THEN 1 ELSE 0 END) AS launch_count,
    SUM(CASE WHEN Possession_Status
        = 'Under Construction' THEN 1 ELSE 0 END) AS under_construction_count
FROM housing_sales;

