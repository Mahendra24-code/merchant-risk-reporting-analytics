# merchant-risk-reporting-analytics
# Merchant Operational Risk, Governance & Remediation Analytics

An end-to-end **Operational Risk Reporting & Business Intelligence** portfolio project built with **PostgreSQL, Python, Power BI, and Excel**. Designed for global payment network risk governance workflows, this solution automates tracking across **Operational Risk Events (OREs)**, **Issue Remediation SLAs**, and **PRSA/RCSA Control Assessments**.

> *Disclaimer: Built as an independent educational and portfolio case study modeled on general payment network risk governance standards using PaySim merchant transaction structures and simulated operational risk logs.*

---

## Business Problem Solved
In large-scale merchant payment networks, tracking operational incidents, compliance gaps, and remediation deadlines across manual spreadsheets causes:
1. **Delayed Escalations:** SLA breaches on critical settlement, chargeback, and KYC/AML issues are detected reactively.
2. **Manual Reporting Overhead:** Consolidating regional risk ratings and RCSA control effectiveness for leadership takes hours every week.
3. **Limited Predictive Visibility:** Teams lack forward-looking forecasts of quarterly operational risk exposure and repeat high-risk merchant clusters.

---

## Architecture & Tech Stack
* **Data Engineering & Simulation (`Python / Pandas / NumPy`):** Ingests merchant transaction structures (PaySim) and generates normalized dimension and fact tables (`2,500` merchants, `5,000` OREs/issues, `192` quarterly RCSA control evaluations).
* **Relational Warehouse & Automation (`PostgreSQL`):** Star-schema database (`gmns_risk_governance`) with indexed tables and 4 automated SQL views (`vw_monthly_risk_scorecard`, `vw_open_issue_aging`, `vw_root_cause_pareto`, `vw_rcsa_control_correlation`).
* **Predictive Analytics & Anomaly Detection (`Scikit-Learn / Statsmodels`):**
  * **K-Means Clustering & Z-Score Detection ($Z > 2.5$):** Segments merchants into *Critical Watchlist*, *Elevated Monitoring*, and *Standard Baseline* tiers.
  * **Holt-Winters Exponential Smoothing:** Forecasts 6-month ORE volume and financial exposure with 95% confidence bounds.
* **Executive BI Dashboard (`Power BI / DAX`):** 3-page interactive C-suite report featuring 13 custom DAX measures:
  1. **Page 1 — Executive Risk Scorecard:** Monthly ORE trends, SLA compliance rate, automated detection rate, and regional exposure matrix.
  2. **Page 2 — Root Cause & RCSA Control Governance:** Pareto root-cause drivers, RCSA operating effectiveness breakdown, and open issue escalation queue.
  3. **Page 3 — Merchant Watchlist & 6-Month Forecast:** K-Means risk segmentation and historical vs. predicted exposure trajectory.

---

## Repository Structure
```text
merchant-risk-reporting-analytics/
├── data/
│   └── processed/                    # Clean analytical CSVs & ML outputs
├── sql/
│   ├── 01_risk_schema.sql            # Normalized star-schema DDL & indexes
│   └── 02_kpi_views.sql              # Automated views for SLA aging, Pareto & RCSA
├── python/
│   ├── 01_generate_risk_data.ipynb   # Data ingestion & operational risk pipeline
│   └── 02_risk_anomaly_forecast.ipynb # K-Means clustering & 6-month forecast
├── powerbi/
│   └── Merchant_Risk_Governance.pbix # 3-page C-suite Power BI dashboard
├── screenshots/                      # Dashboard & SQL output previews
└── README.md
