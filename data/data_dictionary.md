# Data dictionary

File: `data/marketing_campaign_dataset.csv` — 200,000 rows, 16 columns, 2021-01-01 to 2021-12-31.
Source: Hugging Face, `federicomoreno/marketing-campaign-performance-200k`.
No licence is stated on the dataset page (checked 2026-12-06); the dataset is
attributed to its uploader, `federicomoreno`. Check the dataset page before any
commercial use.

| Column | Type (raw) | Description |
|---|---|---|
| Campaign_ID | int | Unique campaign identifier (1–200,000, no duplicates) |
| Company | string | Fictional company: Alpha Innovations, DataTech Solutions, Innovate Industries, NexGen Systems, TechCorp |
| Campaign_Type | string | Email, Search, Display, Social Media, Influencer |
| Target_Audience | string | Men 18-24, Men 25-34, Women 25-34, Women 35-44, All Ages |
| Duration | string | 15, 30, 45 or 60 days |
| Channel_Used | string | Email, Facebook, Google Ads, Instagram, Website, YouTube |
| Conversion_Rate | float | Given conversion rate, 0.01–0.15 (mean 0.08) |
| Acquisition_Cost | string | Dollar amount as text, e.g. `"$16,174.00"`; $5,000–$20,000, mean $12,504. Parsed to `Acquisition_Cost_USD` in the analysis. This is a per-campaign amount, **not** total media spend. |
| ROI | float | Given ROI, 2.00–8.00 (mean 5.00, median 5.01). Supplied, not derived from revenue/cost. |
| Location | string | Chicago, Houston, Los Angeles, Miami, New York |
| Language | string | English, French, German, Mandarin, Spanish |
| Clicks | int | 100–1,000 per campaign; total 109,954,406 |
| Impressions | int | 1,000–10,000 per campaign; total 1,101,460,304 |
| Engagement_Score | int | 1–10, no documented definition (mean 5.5) |
| Customer_Segment | string | Fashionistas, Foodies, Health & Wellness, Outdoor Adventurers, Tech Enthusiasts |
| Date | date | Campaign date, 2021-01-01 to 2021-12-31 |

## Derived columns (notebook / app)
- `CTR = Clicks / Impressions` per campaign. Headline CTR = total clicks / total impressions = 9.98%.
- `CPC_proxy = Acquisition_Cost_USD / Clicks` (overall $22.74). A proxy only — **not CPA**, because there is no spend column.

## Data quality (verified)
- 0 missing values in every column; 0 duplicated rows; 0 duplicated `Campaign_ID`.
- No CTR above 1 (max 0.992); no ROI below 0 or above 8.
