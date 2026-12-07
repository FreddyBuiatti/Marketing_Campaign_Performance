-- Marketing Campaign Performance — SQL analysis
-- Dataset: federicomoreno/marketing-campaign-performance-200k (200,000 rows, 2021)
-- Run with DuckDB:  duckdb -c ".read sql/analysis.sql"   (from the project root)
--   (DuckDB reads the CSV directly; no import step needed.)
-- Or load the CSV into PostgreSQL as table `campaigns` first and run the
-- queries as-is. Acquisition_Cost is stored as a string ("$16,174.00"),
-- so it is parsed to a number in every query that uses it.
-- NOTE: there is no spend or revenue column in this dataset, so true CPA
-- and ROAS cannot be computed. `cost_per_click_proxy` below is
-- Acquisition_Cost / Clicks — a proxy, not CPA. See README.md.

-- Q1. Overall KPIs: how big is the dataset and how did it perform overall?
SELECT
    COUNT(*) AS campaigns,
    MIN(Date) AS first_date,
    MAX(Date) AS last_date,
    SUM(Clicks) AS total_clicks,
    SUM(Impressions) AS total_impressions,
    ROUND(1.0 * SUM(Clicks) / SUM(Impressions), 4) AS overall_ctr,
    ROUND(AVG(Conversion_Rate), 4) AS mean_conversion_rate,
    ROUND(AVG(ROI), 3) AS mean_roi,
    ROUND(MEDIAN(ROI), 3) AS median_roi,
    ROUND(AVG(CAST(REPLACE(REPLACE(Acquisition_Cost, '$', ''), ',', '') AS DOUBLE)), 2)
        AS mean_acquisition_cost_usd
FROM read_csv('data/marketing_campaign_dataset.csv', header = true);

-- Q2. CTR and ROI by channel — is any channel actually better?
SELECT
    Channel_Used AS channel,
    COUNT(*) AS campaigns,
    ROUND(1.0 * SUM(Clicks) / SUM(Impressions), 4) AS ctr,
    ROUND(AVG(ROI), 3) AS mean_roi,
    ROUND(MEDIAN(ROI), 3) AS median_roi,
    ROUND(AVG(Conversion_Rate), 4) AS mean_conversion_rate,
    ROUND(AVG(Engagement_Score), 2) AS mean_engagement
FROM read_csv('data/marketing_campaign_dataset.csv', header = true)
GROUP BY Channel_Used
ORDER BY mean_roi DESC;

-- Q3. ROI and conversion by campaign type
SELECT
    Campaign_Type AS campaign_type,
    COUNT(*) AS campaigns,
    ROUND(1.0 * SUM(Clicks) / SUM(Impressions), 4) AS ctr,
    ROUND(AVG(ROI), 3) AS mean_roi,
    ROUND(AVG(Conversion_Rate), 4) AS mean_conversion_rate
FROM read_csv('data/marketing_campaign_dataset.csv', header = true)
GROUP BY Campaign_Type
ORDER BY mean_roi DESC;

-- Q4. Cost-per-click proxy by channel (Acquisition_Cost / Clicks — proxy, not CPA)
SELECT
    Channel_Used AS channel,
    COUNT(*) AS campaigns,
    ROUND(SUM(CAST(REPLACE(REPLACE(Acquisition_Cost, '$', ''), ',', '') AS DOUBLE))
          / SUM(Clicks), 2) AS cost_per_click_proxy_usd,
    ROUND(AVG(CAST(REPLACE(REPLACE(Acquisition_Cost, '$', ''), ',', '') AS DOUBLE)), 2)
        AS mean_acquisition_cost_usd
FROM read_csv('data/marketing_campaign_dataset.csv', header = true)
GROUP BY Channel_Used
ORDER BY cost_per_click_proxy_usd;

-- Q5. Best and worst channel x campaign-type combinations by ROI
SELECT
    Channel_Used AS channel,
    Campaign_Type AS campaign_type,
    COUNT(*) AS campaigns,
    ROUND(AVG(ROI), 3) AS mean_roi,
    ROUND(AVG(Conversion_Rate), 4) AS mean_conversion_rate
FROM read_csv('data/marketing_campaign_dataset.csv', header = true)
GROUP BY Channel_Used, Campaign_Type
ORDER BY mean_roi DESC;

-- Q6. Does the engagement score predict conversion? (compare engagement bands)
SELECT
    CASE
        WHEN Engagement_Score <= 3 THEN '1-3'
        WHEN Engagement_Score <= 5 THEN '4-5'
        WHEN Engagement_Score <= 7 THEN '6-7'
        ELSE '8-10'
    END AS engagement_band,
    COUNT(*) AS campaigns,
    ROUND(AVG(Conversion_Rate), 4) AS mean_conversion_rate,
    ROUND(AVG(ROI), 3) AS mean_roi,
    ROUND(AVG(1.0 * Clicks / Impressions), 4) AS mean_ctr
FROM read_csv('data/marketing_campaign_dataset.csv', header = true)
GROUP BY engagement_band
ORDER BY engagement_band;

-- Q7. Monthly trend: is performance improving or flat over 2021?
SELECT
    strftime(CAST(Date AS DATE), '%Y-%m') AS month,
    COUNT(*) AS campaigns,
    ROUND(AVG(ROI), 3) AS mean_roi,
    ROUND(AVG(Conversion_Rate), 4) AS mean_conversion_rate,
    ROUND(1.0 * SUM(Clicks) / SUM(Impressions), 4) AS ctr
FROM read_csv('data/marketing_campaign_dataset.csv', header = true)
GROUP BY month
ORDER BY month;

-- Q8. ROI distribution and audience segments — where are the high-ROI campaigns?
SELECT
    Target_Audience AS audience,
    Customer_Segment AS segment,
    COUNT(*) AS campaigns,
    ROUND(AVG(ROI), 3) AS mean_roi,
    ROUND(100.0 * SUM(CASE WHEN ROI >= 6 THEN 1 ELSE 0 END) / COUNT(*), 1)
        AS pct_roi_ge_6,
    ROUND(AVG(Conversion_Rate), 4) AS mean_conversion_rate
FROM read_csv('data/marketing_campaign_dataset.csv', header = true)
GROUP BY Target_Audience, Customer_Segment
ORDER BY mean_roi DESC
LIMIT 10;
