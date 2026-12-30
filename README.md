# IKEA Gifting — Customer Analytics & RFM Segmentation

An end-to-end customer analytics project built with **SQL Server (T-SQL)**, **Python (Pandas)**, and **Power BI** to identify high-value customer segments and flag churn risk across two years of UK non-store giftware and home decor transactions (December 2009 – December 2011).

---

## Business Objective

IKEA Gifting serves both individual shoppers and wholesale buyers, without a structured view of which customers generate the most revenue or which are showing signs of disengagement. This initiative:

- Segments the customer base using **RFM (Recency, Frequency, Monetary)** analysis.
- Flags churn risk using a fixed **90-day inactivity threshold**.
- Tracks customer value, retention, and geographic performance over time.
- Equips Marketing, CRM, and Retention teams with targeted next steps per segment.

### Key Business Questions

1. Who are our most valuable customers, and how much revenue do they contribute?
2. Which customers have gone quiet and are at risk of churning?
3. How do customer value and retention trend month over month and year over year?
4. How do customer value and churn risk differ across geographic markets?
5. What concrete actions should the business take for each customer segment?

---

## Repository Structure

```text
ikea-gifting-customer-analytics/
├── docs/
│   ├── IKEA Gifting BRD.docx
│   └── images/                          # Dashboard screenshots for preview
├── data/
│   ├── raw/
│   │   ├── online_retail_II page 1.csv
│   │   └── online_retail_II page 2.csv
│   └── processed/
│       ├── RetailCleaned.csv            # Cleaned & deduplicated output from SQL
│       └── EcommerceDashboardData.xlsx  # Final RFM-enriched dataset for Power BI
├── sql/
│   ├── 01_Counting_rows_fromboth.sql
│   ├── 02_combine_table_UNION_ALL.sql
│   ├── 03_combine_confirmation.sql
│   └── 04_Data_Exploration.sql
├── notebooks/
│   └── IKEA RFM Segmentation.ipynb
├── powerbi/
│   └── Dashboard_IKEA.pbix
├── .gitignore
├── requirements.txt
└── README.md
```

---

## Data Source

- **Dataset:** Online Retail II (UCI Machine Learning Repository, donated by Daqing Chen)
- **Coverage:** December 2009 – December 2011 (1,067,371 transaction rows per the BRD)
- **Fields:** `Invoice`, `StockCode`, `Description`, `Quantity`, `InvoiceDate`, `Price`, `Customer_ID`, `Country`

> **Note on large files:** The raw CSV files (~43–44 MB each) and `EcommerceDashboardData.xlsx` (>45 MB) exceed GitHub's 25 MB browser upload limit. If they are tracked with Git LFS, run `git lfs pull` after cloning. Otherwise, download the source data from the UCI Machine Learning Repository and re-run the pipeline below.

---

## Methodology & Pipeline

### 1. Data Ingestion, Validation & Cleaning (SQL Server)

Run the scripts in `sql/` in numerical order:

1. **`01_Counting_rows_fromboth.sql`** — Checks source row counts for `dbo.[Year 2009-2010]` and `dbo.[Year 2010-2011]`.
2. **`02_combine_table_UNION_ALL.sql`** — Combines both yearly tables with `UNION ALL`, safely parses `InvoiceDate` (formats `120` and `105`), converts `Price` to `decimal(10,2)`, adds a `SourceSheet` column, and loads `dbo.RetailCombined`.
3. **`03_combine_confirmation.sql`** — Audits `Total_Rows`, `Failed_Dates`, and `Failed_Prices` to confirm clean type conversions.
4. **`04_Data_Exploration.sql`** — Checks missing `Customer_ID`, zero/negative `Quantity`, missing `Description`, and exact duplicates, then deduplicates rows using `ROW_NUMBER()` into `dbo.RetailCleaned`.

Export `dbo.RetailCleaned` as `data/processed/RetailCleaned.csv`.

### 2. RFM Segmentation & Churn Flagging (Python)

Open and run `notebooks/IKEA RFM Segmentation.ipynb`:

- Filters to completed customer purchases (`Customer_ID` not null and `Quantity > 0`).
- Calculates RFM metrics relative to snapshot date **`2011-12-10`**:
  - **Recency:** Days since the customer's most recent purchase.
  - **Frequency:** Count of distinct `Invoice` transactions.
  - **Monetary:** Total spend (`Quantity × Price`).
- Scores **R**, **F**, and **M** from `1` to `5` using quintiles (`pd.qcut`, with `rank(method='first')` for Frequency).
- Assigns a churn flag: `IsChurned = True` if `Recency > 90` days.
- Merges RFM scores, segment labels, and churn flags back onto transaction rows, adds `InvoiceMonth` and `Revenue`, and exports `data/processed/EcommerceDashboardData.xlsx`.

#### Customer Segment Rules

| Segment | Rule | Description |
| --- | --- | --- |
| **Champions** | `R ≥ 4`, `F ≥ 4`, `M ≥ 4` | High recency, frequency, and spend — most valuable customers |
| **Loyal** | `R ≥ 3`, `F ≥ 3` | Consistent repeat buyers with moderate to high value |
| **At Risk** | `R ≤ 2`, `F ≥ 3` | Previously frequent buyers whose recency has dropped |
| **New** | `R ≥ 4`, `F ≤ 2` | Recent first-time or low-frequency customers |
| **Needs Attention** | `R = 3`, `F ≤ 2` | Moderate recency with low purchase frequency |
| **Lost** | All other customers | No meaningful recent activity |

### 3. Interactive Dashboard (Power BI)

Open `powerbi/Dashboard_IKEA.pbix` in Power BI Desktop. Per the BRD, the report includes three pages:

1. **Home / Navigation Page** — Executive landing page and page navigation.
2. **Business Overview Page** — Revenue, orders, customers, and trend views.
3. **RFM Analysis Page** — Segment distribution, revenue contribution, churn risk, and drill-downs.

&lt;!-- Add screenshots once exported to docs/images/:



--&gt;

---

## Recommended Next Steps by Segment

| Segment | Suggested Action |
| --- | --- |
| **Champions** | Early access, VIP perks, referral incentives, and retention focus |
| **Loyal** | Loyalty rewards, bundle offers, and upsell campaigns |
| **At Risk** | Targeted win-back outreach with personalized reactivation offers |
| **New** | Onboarding emails and second-purchase incentives |
| **Needs Attention** | Re-engagement reminders featuring best-selling giftware |
| **Lost** | Low-cost reactivation test or suppression from high-spend campaigns |

---

## How to Reproduce Locally

1. Clone this repository:
   ```bash
   git clone https://github.com/<your-username>/ikea-gifting-customer-analytics.git
   cd ikea-gifting-customer-analytics
   ```
2. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Run SQL scripts `01` through `04` in SQL Server and export `dbo.RetailCleaned` to `data/processed/RetailCleaned.csv`.
4. Update the file paths in `notebooks/IKEA RFM Segmentation.ipynb` if running from `notebooks/`:
   - Read: `'../data/processed/RetailCleaned.csv'`
   - Write: `'../data/processed/EcommerceDashboardData.xlsx'`
5. Run all cells in the notebook, then open `powerbi/Dashboard_IKEA.pbix` and refresh the data source path.

---

## Limitations & Assumptions

- Churn uses a fixed **90-day inactivity threshold** for interpretability rather than a statistically derived cutoff.
- Wholesale and individual retail customers are **not separated** unless distinguishable in the underlying data.
- Analysis covers **historical transactions only** and excludes external factors such as promotional calendars or seasonality drivers.

---

## Author

Abhishek Bhadu 
Prepared for the IKEA Gifting Customer Analytics Initiative(open sourced data)
