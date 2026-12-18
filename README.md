# merchant-risk-reporting-analytics
# Merchant Operational Risk, Governance & Remediation Analytics

An end-to-end **Operational Risk Reporting & Business Intelligence** portfolio project built with **PostgreSQL, Python, Power BI, and Excel**. Designed for global payment network risk governance workflows, this solution automates tracking across **Operational Risk Events (OREs)**, **Issue Remediation SLAs**, and **PRSA/RCSA Control Assessments**.

> **Disclaimer:** Built as an independent educational and portfolio case study modeled on general payment network risk governance standards using public Kaggle **PaySim** merchant transaction structures and simulated operational risk logs.

---

## Business Problem Solved

In large-scale merchant payment networks, tracking operational incidents, compliance gaps, and remediation deadlines across manual spreadsheets causes:

1. **Delayed Escalations:** SLA breaches on critical settlement, chargeback, and KYC/AML issues are detected reactively rather than proactively.
2. **Manual Reporting Overhead:** Consolidating regional risk ratings, open issue aging, and RCSA control effectiveness for leadership takes hours every week.
3. **Limited Predictive Visibility:** Risk teams lack forward-looking forecasts of quarterly operational risk exposure and repeat high-risk merchant clusters.

---

## Architecture & End-to-End Pipeline

```text
Kaggle PaySim Transaction Structure (Raw CSV - gitignored)
        │
        ▼
Python Data Pipeline (Pandas / NumPy)
  • Normalized Dimension & Fact Tables (2,500 Merchants, 5,000 OREs, 192 RCSA Evaluations)
  • K-Means Clustering & Z-Score Anomaly Detection (Z > 2.5)
  • Holt-Winters Exponential Smoothing (6-Month Forecast w/ 95% CI)
        │
        ▼
PostgreSQL Data Warehouse (gmns_risk_governance)
  • Star-Schema Tables & Indexes
  • 4 Automated SQL Reporting Views
        │
        ├──────────────────────────────┐
        ▼                              ▼
Power BI Executive Dashboard     Excel Validation Workbook
  • 3 Interactive Pages            • Operational Risk Tracking
  • 13 Custom DAX Measures         • COUNTIF/SUMIF Reconciliation
```

---

## Tech Stack & Key Components

### 1. Data Engineering & Simulation (`Python` / `Pandas` / `NumPy`)
* Ingests merchant transaction structures based on **PaySim** and generates normalized dimension and fact tables covering **2,500 merchants**, **5,000 OREs/issues**, and **192 quarterly RCSA control evaluations**.
* Outputs cleaned datasets into `data/processed/` (`merchant_risk_clusters.csv`, `ore_exposure_forecast.csv`).

### 2. Relational Warehouse & Automation (`PostgreSQL`)
* Star-schema database (`gmns_risk_governance`) with indexed tables and **4 automated SQL views**:
  * `vw_monthly_risk_scorecard` — Monthly ORE counts, exposure, and SLA compliance trends.
  * `vw_open_issue_aging` — Aging buckets and escalation tracking for overdue remediations.
  * `vw_root_cause_pareto` — Ranked operational failure drivers and cumulative exposure share.
  * `vw_rcsa_control_correlation` — Links control operating effectiveness ratings to actual ORE occurrences.

### 3. Predictive Analytics & Anomaly Detection (`Scikit-Learn` / `Statsmodels`)
* **K-Means Clustering & Z-Score Detection ($Z > 2.5$):** Segments merchants into *Critical Watchlist*, *Elevated Monitoring*, and *Standard Baseline* tiers based on incident frequency and financial exposure.
* **Holt-Winters Exponential Smoothing:** Forecasts 6-month ORE volume and financial exposure with 95% confidence bounds.

### 4. Executive BI Dashboard (`Power BI` / `DAX`)
A 3-page interactive C-suite report (`powerbi/Merchant_Risk_Governance.pbix`) featuring **13 custom DAX measures**:
* **Page 1 — Executive Risk Scorecard:** Monthly ORE trends, SLA compliance rate, automated detection rate, and regional exposure matrix.
* **Page 2 — Root Cause & RCSA Control Governance:** Pareto root-cause drivers, RCSA operating effectiveness breakdown, and open issue escalation queue.
* **Page 3 — Merchant Watchlist & 6-Month Forecast:** K-Means risk segmentation and historical vs. predicted exposure trajectory.

### 5. Excel Tracking & Validation (`excel/`)
* **`Operational_Risk_Tracking_and_Validation.xlsx`:** Loads processed CSV outputs via Power Query (`From Text/CSV`) and uses dynamic `COUNTIF`/`SUMIF` summary tables to reconcile Python/SQL totals directly against Power BI KPI cards.

---

## Repository Structure

```text
merchant-risk-reporting-analytics/
│
├── data/
│   └── processed/                  # Cleaned risk datasets, merchant clusters, & 6-month forecast CSVs
├── excel/                          # Operational risk tracking & reconciliation workbook (.xlsx)
├── powerbi/                        # 3-page Merchant_Risk_Governance.pbix executive dashboard
├── python/                         # ORE data pipeline, K-Means segmentation, & Holt-Winters scripts
├── screenshorts/                   # Power BI executive dashboard screenshots (Pages 1–3)
├── sql/                            # PostgreSQL star-schema setup, indexes, & automated KPI views
├── .gitignore                      # Excludes large raw PaySim CSV files in data/raw/
└── README.md                       # Project documentation
```

---

## How to Reproduce Locally

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Mahendra24-code/merchant-risk-reporting-analytics.git
   cd merchant-risk-reporting-analytics
   ```
2. **Download the raw dataset (Optional):**
   Place the Kaggle PaySim CSV inside `data/raw/` (this folder is excluded from Git via `.gitignore` due to the 100 MB GitHub file limit).
3. **Run the Python pipeline:**
   Execute the scripts inside `python/` to regenerate the processed CSVs in `data/processed/`.
4. **Set up PostgreSQL:**
   Run the SQL scripts inside `sql/` to create the `gmns_risk_governance` schema, load the processed data, and build the 4 reporting views.
5. **Explore the Dashboards & Workbook:**
   * Open `powerbi/Merchant_Risk_Governance.pbix` in **Power BI Desktop** to inspect the data model, DAX measures, and visuals.
   * Open `excel/Operational_Risk_Tracking_and_Validation.xlsx` in **Excel** to verify the reconciled totals.

---

## Dashboard Previews

Screenshots of all three dashboard pages are stored in the [`screenshorts/`](./screenshorts) folder:
* **Page 1:** Executive Risk Scorecard
* **Page 2:** Root Cause & RCSA Control Governance
* **Page 3:** Merchant Watchlist & 6-Month Forecast

---

## Author

**Mahendra** — [GitHub @Mahendra24-code](https://github.com/Mahendra24-code)
