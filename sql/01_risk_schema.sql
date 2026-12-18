-- =========================================================================
-- FILE: sql/01_risk_schema.sql
-- PURPOSE: Create normalized Star Schema for Merchant Operational Risk & RCSA
-- =========================================================================

-- 1. Drop existing tables if re-running from scratch
DROP TABLE IF EXISTS fact_operational_risk_events CASCADE;
DROP TABLE IF EXISTS fact_rcsa_controls CASCADE;
DROP TABLE IF EXISTS dim_merchants CASCADE;

-- 2. Dimension Table: Merchants
CREATE TABLE dim_merchants (
    merchant_id VARCHAR(20) PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    region VARCHAR(30) NOT NULL,
    industry_sector VARCHAR(50) NOT NULL,
    merchant_tier VARCHAR(30) NOT NULL,
    monthly_charge_volume_usd NUMERIC(15, 2) NOT NULL,
    onboarding_risk_rating VARCHAR(20) NOT NULL
);

-- 3. Fact Table: Operational Risk Events (OREs) & Remediation Issues
CREATE TABLE fact_operational_risk_events (
    ore_id VARCHAR(20) PRIMARY KEY,
    issue_id VARCHAR(20) UNIQUE NOT NULL,
    merchant_id VARCHAR(20) REFERENCES dim_merchants(merchant_id),
    region VARCHAR(30) NOT NULL,
    reported_date DATE NOT NULL,
    closed_date DATE NULL,
    risk_category VARCHAR(60) NOT NULL,
    root_cause VARCHAR(80) NOT NULL,
    severity VARCHAR(20) NOT NULL,
    remediation_status VARCHAR(40) NOT NULL,
    sla_target_days INT NOT NULL,
    days_open INT NOT NULL,
    sla_breached_flag INT NOT NULL CHECK (sla_breached_flag IN (0, 1)),
    financial_exposure_usd NUMERIC(15, 2) NOT NULL,
    automated_detection_flag INT NOT NULL CHECK (automated_detection_flag IN (0, 1))
);

-- 4. Fact Table: PRSA / RCSA Control Assessments
CREATE TABLE fact_rcsa_controls (
    assessment_id VARCHAR(20) PRIMARY KEY,
    assessment_quarter VARCHAR(10) NOT NULL,
    region VARCHAR(30) NOT NULL,
    control_id VARCHAR(20) NOT NULL,
    control_name VARCHAR(100) NOT NULL,
    mapped_risk_category VARCHAR(60) NOT NULL,
    design_effectiveness VARCHAR(30) NOT NULL,
    operating_effectiveness VARCHAR(30) NOT NULL,
    residual_risk_rating VARCHAR(20) NOT NULL,
    control_automation_pct NUMERIC(5, 2) NOT NULL
);

-- 5. Indexes for faster Power BI & Analytical Query performance
CREATE INDEX idx_ore_region_date ON fact_operational_risk_events(region, reported_date);
CREATE INDEX idx_ore_category_sev ON fact_operational_risk_events(risk_category, severity);
CREATE INDEX idx_rcsa_quarter_reg ON fact_rcsa_controls(assessment_quarter, region);

-- 6. Bulk Load Data from Processed CSVs
-- NOTE: If pgAdmin throws a 'Permission denied' error on COPY, use the GUI Import/Export
-- method described right below this script.
COPY dim_merchants
FROM 'C:\Users\MAHENDRA\Downloads\merchant-risk-reporting-analytics\data\processed/dim_merchants.csv'
DELIMITER ',' CSV HEADER;

COPY fact_operational_risk_events
FROM 'C:\Users\MAHENDRA\Downloads\merchant-risk-reporting-analytics\data\processed/fact_operational_risk_events.csv'
DELIMITER ',' CSV HEADER NULL '';

COPY fact_rcsa_controls
FROM 'C:\Users\MAHENDRA\Downloads\merchant-risk-reporting-analytics\data\processed/fact_rcsa_controls.csv'
DELIMITER ',' CSV HEADER;

-- 7. Row-Count Verification Query (Expected: 2500, 5000, 192)
SELECT 'dim_merchants' AS table_name, COUNT(*) AS row_count FROM dim_merchants
UNION ALL
SELECT 'fact_operational_risk_events', COUNT(*) FROM fact_operational_risk_events
UNION ALL
SELECT 'fact_rcsa_controls', COUNT(*) FROM fact_rcsa_controls;