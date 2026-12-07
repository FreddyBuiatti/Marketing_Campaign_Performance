# Marketing Campaign Performance

Which channels, campaign types and audiences actually perform better — and should budget move between them?

**Author:** Frederico Bonatti Buiatti e Espindola (Freddy Buiatti) — Junior Data Analyst, Olimpo Tech
**Skills shown:** Python (pandas, matplotlib, SciPy), SQL (DuckDB/PostgreSQL), hypothesis testing, Streamlit, KPI definition (CTR, conversion rate, ROI, cost-per-click proxy)

## Business question

A marketing team runs campaigns across 6 channels and 5 campaign types. It wants to know where performance is genuinely better, so it can shift budget — or whether the differences are just noise.

## Dataset

- **Source:** Hugging Face, [`federicomoreno/marketing-campaign-performance-200k`](https://huggingface.co/datasets/federicomoreno/marketing-campaign-performance-200k) — file `data/marketing_campaign_dataset.csv` (included in this repo, 25.7 MB).
- **Size:** 200,000 campaigns, 2021-01-01 to 2021-12-31, 5 fictional companies, 5 US cities.
- **Licence/attribution:** no licence is stated on the dataset page (checked 2026-12-06). Dataset attributed to its Hugging Face uploader, `federicomoreno`. Check the dataset page before any commercial use.
- **Quality (verified):** 0 missing values in any column, 0 duplicated rows, 0 duplicated `Campaign_ID`.

## Methods

1. **Cleaning:** parsed `Acquisition_Cost` from strings like `"$16,174.00"` to numeric USD; parsed `Date` to datetime; derived `CTR = Clicks / Impressions` and a cost-per-click proxy.
2. **EDA:** overall KPIs, CTR/ROI by channel, campaign type, customer segment, audience, duration, company, location and language; monthly trend; engagement bands.
3. **Hypothesis testing:** one-way ANOVA + Kruskal-Wallis for ROI by channel; one-way ANOVA for conversion rate by campaign type.
4. **SQL:** 8 business questions answered in `sql/analysis.sql`, tested with DuckDB against the CSV.
5. **Dashboard:** Streamlit app with filters by channel, campaign type and segment (`app.py`).

## Key findings (all computed from the 200,000 rows)

1. **Overall performance is strong on paper:** 109,954,406 clicks on 1,101,460,304 impressions — overall CTR **9.98%** (note: the mean per-campaign CTR is 14.0%; the ratio of sums is the correct headline CTR). Mean conversion rate **8.0%** (range 1–15%); mean ROI **5.00** (median 5.01, range 2.00–8.00). 33.5% of campaigns have ROI ≥ 6 and 16.8% have ROI ≥ 7.
2. **No channel wins.** Mean ROI by channel: Facebook 5.019, Website 5.014, Google Ads 5.003, Email 4.997, YouTube 4.994, Instagram 4.989 — a spread of just 0.03 points against an ROI standard deviation of 1.73. CTR is 9.91–10.02% on every channel, and conversion is 7.99–8.03% on every channel.
3. **No campaign type wins either.** Influencer 5.011 vs Social Media 4.992 — a 0.019-point gap. Customer segments differ by at most 0.005 ROI points; audiences by 0.038 (Men 25–34: 5.021, Men 18–24: 4.983).
4. **Engagement score does not predict conversion.** Correlation with conversion rate is −0.001 and with ROI is 0.001. Campaigns scored 1–3 convert at 8.01% — exactly the same as campaigns scored 8–10 (8.01%).
5. **Performance is flat over time and across every other split.** Monthly mean ROI stays between 4.98 (March) and 5.03 (September). Duration (15–60 days), company, location and language all move mean ROI by ≤ 0.03 points. Even the best channel × type combo (Facebook × Search, 5.033) vs the worst (YouTube × Email, 4.957) spans only 0.076 points.
6. **The statistical tests agree: the differences are noise.** ANOVA for ROI by channel: F = 1.55, **p = 0.171**; Kruskal-Wallis: p = 0.172. ANOVA for conversion rate by campaign type: F = 0.89, **p = 0.470**. With 200,000 rows, these tests would detect even a tiny real effect — the grouping variables genuinely explain almost nothing here.

## Business recommendations

- **Do not reallocate budget between channels or campaign types on the basis of this data.** The observed gaps are within noise; moving spend would be chasing randomness.
- **Do not use the engagement score as a targeting or optimisation signal** until it is validated against real outcomes — here it carries no information about conversion or ROI.
- **Get real spend and revenue before making budget decisions.** The next dataset must include media spend, revenue and conversions per campaign so true CPA and ROAS can be computed (see Limitations).
- **Run controlled A/B tests** instead of comparing historical campaign groups: same audience, same offer, one variable changed, pre-registered success metric.

## What I could *not* compute — and why it matters

- **True CPA and ROAS: not computable.** The dataset has no spend column and no revenue column. `Acquisition_Cost` is a per-campaign dollar amount ($5,000–$20,000, mean $12,504), not total media spend, so `Acquisition_Cost / Clicks` (overall **$22.74**, $22.62–$22.84 by channel) is labelled a **cost-per-click proxy, not CPA**. The supplied ROI (2.00–8.00) cannot be audited against revenue and cost.
- **CTR, CPA, ROAS and CVR as the hiring market defines them** need spend, conversions and revenue per campaign — none of which are in this file. The analysis defines every metric it uses and never presents the proxy as CPA/ROAS.
- **The dataset behaves like uniformly generated synthetic data**: every grouping variable is near-identical, all correlations are ≈ 0.00, and the values sit in suspiciously round ranges (Clicks 100–1,000, Impressions 1,000–10,000, ROI 2–8). That is itself a finding — and a reason not to over-claim.

## How to run

```bash
# Notebook (needs pandas, matplotlib, scipy)
pip install pandas matplotlib scipy
jupyter nbconvert --to notebook --execute notebooks/analysis.ipynb --output analysis.ipynb

# SQL (DuckDB reads the CSV directly, from the project root)
duckdb -c ".read sql/analysis.sql"

# Dashboard
pip install -r requirements.txt
streamlit run app.py
```

## Project structure

```
marketing-campaign-performance/
├── README.md
├── app.py                    # Streamlit dashboard
├── requirements.txt
├── data/
│   ├── marketing_campaign_dataset.csv   # 200,000 rows (25.7 MB)
│   ├── data_dictionary.md
│   └── download_data.py      # re-downloads the CSV from Hugging Face
├── notebooks/
│   └── analysis.ipynb        # executed notebook (18 cells, 0 errors)
└── sql/
    └── analysis.sql          # 8 business questions, tested with DuckDB
```
