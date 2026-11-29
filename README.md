# CFPB Complaint Analysis: Bank of America, Wells Fargo and Truist

## Business question

How do consumer complaints about Bank of America, Wells Fargo and Truist compare, and what happens after a complaint is filed? This project looks at what customers complain about, how often the bank's response includes relief, how quickly banks respond, and where complaints are concentrated geographically.

![Overview dashboard](images/dashboard_overview.png)

## Key findings

- **Relief rates differ a lot between banks.** Of complaints that were closed, 30.1% of Bank of America's ended with relief, compared with 20.6% for Wells Fargo and 9.5% for Truist. The overall rate was 23.6%.
- **Truist has the lowest relief rate in 5 of 6 product groups.** Wells Fargo is lowest in mortgage (9.1%), where Truist (17.3%) and Bank of America (17.1%) are nearly tied.
- **Bank of America leads on checking and credit cards** (41.6% and 39.5%). **Wells Fargo leads on credit reporting, vehicle loans and the "other" group.**
- **Complaint volume is steady.** Monthly complaints stayed between about 4,200 and 5,100 across the full months in the data.
- **The most common issue is "managing an account."** Incorrect information on a credit report is second.
- **Companies almost always respond on time.** The on-time response rate is 99.7% overall (Bank of America 99.4%, Truist 99.9%, Wells Fargo 100.0%), so timeliness does not separate the banks much.
- **North Carolina ranks 12th of 52** (50 states, DC and Puerto Rico) at 17.2 complaints per 100,000 residents, about 1.8 times the median of 9.75. DC and Wyoming rank highest, but their counts are small, so those rates are less reliable.

### Relief rate by product and bank (closed complaints only)

| Product group | Bank of America | Truist | Wells Fargo |
|---|---|---|---|
| Checking and savings | 41.6% | 11.2% | 17.6% |
| Credit card | 39.5% | 11.5% | 26.3% |
| Credit reporting | 12.5% | 3.9% | 29.2% |
| Mortgage | 17.1% | 17.3% | 9.1% |
| Other | 11.0% | 8.4% | 18.9% |
| Vehicle loan | 10.9% | 9.1% | 18.3% |

![Relief rate heatmap](images/relief_rate_heatmap.png)

![Products, banks and states dashboard](images/dashboard_products_banks.png)

## Data

- **Source:** the CFPB Consumer Complaint Database (consumerfinance.gov), exported from the website.
- **Scope:** 54,294 complaints received from Nov 27, 2025 to Nov 25, 2026, filtered to three companies: Bank of America (25,411), Wells Fargo (22,996) and Truist (5,887).
- **Closed complaints:** 50,401. The other 3,893 were still "In progress" and are excluded from relief rates.
- **Population data:** 2025 state population estimates from the US Census Bureau, used to compute complaints per 100,000 residents.

## Tools

Python (pandas, matplotlib, seaborn) in Jupyter notebooks, SQLite and SQL, and Power BI.

## Method

1. **Download.** Exported the complaints from the CFPB website, filtered to the three banks and the one-year date range (`data/raw/complaints.csv`, not included in this repo).
2. **Explore** (`notebooks/01_explore.ipynb`). Checked row counts, missing values, company names, products and date range.
3. **Clean and engineer features** (`notebooks/02_clean.ipynb`). Shortened bank names, grouped products into six product groups, and built flags for closed complaints (`is_closed`), relief (`got_relief`) and on-time response (`is_timely`), plus `year_month` and `full_month`. Saved to `data/processed/complaints_clean.csv`.
4. **SQL analysis** (`notebooks/03_sql.ipynb`, `sql/analysis_queries.sql`). Loaded the clean data into SQLite and wrote six queries:
   - monthly complaints by bank
   - relief rate by bank
   - relief rate by bank and product (minimum 100 complaints)
   - top 3 issues per product (CTE with `ROW_NUMBER`)
   - month-over-month change (`LAG`)
   - product mix per bank
5. **State rates** (`notebooks/04_state_rates.ipynb`). Joined state complaint counts to 2025 Census population estimates and calculated complaints per 100,000 residents.
6. **Dashboard** (`powerbi/cfpb_complaints_dashboard.pbix`). Built a two-page Power BI report with a date table, DAX measures and slicers for bank, product group and date.

### Definitions

- **Relief:** a closed complaint whose company response was "Closed with monetary relief" or "Closed with non-monetary relief".
- **Relief rate:** complaints with relief divided by closed complaints. Complaints still "In progress" are excluded.
- **On-time rate:** complaints where the company responded on time divided by all complaints.
- **Full month:** a month that is not the first or last month in the data. The first and last months are partial because of the CFPB's publication lag, so the trend line leaves them out.

### Checking the numbers

The same totals were calculated in SQL, pandas and Power BI and they match: 54,294 complaints, 50,401 closed, and a 23.6% overall relief rate.

## Dashboard

- **Page 1, Overview:** headline numbers (total complaints, relief rate, on-time rate), a monthly trend line, and slicers for bank, product group and date.
- **Page 2, Products and banks:** complaints by product, a relief rate heatmap by product and bank, the top 10 complaint issues, and a state map of complaints per 100,000 residents.
- The state map and state table summarize all banks and products, so they do not respond to the slicers. Puerto Rico is in the data but is not drawn on the map.

## Limitations

- **Complaint counts are not adjusted for the size of each bank.** Bank of America and Wells Fargo have far more customers than Truist, so more complaints does not mean worse service. Relief rates are compared as shares, which is fairer, but they are not adjusted for customer base either.
- **Complaints are not a random sample.** Only customers who chose to file are included, and the CFPB does not verify every claim.
- **Relief rate is not a measure of whether a complaint was justified.** It reflects how the company reported closing the complaint.
- **Product mix differs by bank,** so part of the gap in overall relief rates may come from the types of complaints each bank receives rather than from how it responds.
- **Small places are unreliable.** States such as Wyoming and DC can show a high rate from only a few complaints.
- **No text analysis.** The website export does not include complaint narratives.
- **Snapshot in time.** The data reflects the export date and the CFPB's database may change afterward.

## Repository layout

```
.
├── README.md
├── requirements.txt
├── data/
│   └── processed/
│       ├── complaints_clean.csv
│       └── state_rates.csv
├── images/
├── notebooks/
│   ├── 01_explore.ipynb
│   ├── 02_clean.ipynb
│   ├── 03_sql.ipynb
│   └── 04_state_rates.ipynb
├── sql/
│   └── analysis_queries.sql
└── powerbi/
    └── cfpb_complaints_dashboard.pbix
```

## How to reproduce

1. Install Python and create a virtual environment, then run `pip install -r requirements.txt`.
2. Download the complaints from the [CFPB Consumer Complaint Database](https://www.consumerfinance.gov/data-research/consumer-complaints/) filtered to Bank of America, Wells Fargo and Truist, with a one-year date range. Save the file as `data/raw/complaints.csv`.
3. Download the 2025 state population estimates (`NST-EST2025-POP.xlsx`) from the US Census Bureau and save it in `data/raw/`.
4. Run the notebooks in order: `01_explore`, `02_clean`, `03_sql`, `04_state_rates`.
5. Open the `.pbix` file in Power BI Desktop and refresh the data. You may need to point it at your local copy of `data/processed/`.

## Author

Ka'Tara Hawkins
