-- =========================================================================
-- FILE: sql/02_kpi_views.sql
-- PURPOSE: Automated SQL Views for Executive Scorecard, SLA Aging & RCSA Gaps
-- =========================================================================

-- VIEW 1: Monthly Executive Risk Scorecard (Trends, Exposure & Automation Rate)
CREATE OR REPLACE VIEW vw_monthly_risk_scorecard AS
SELECT
    DATE_TRUNC('month', reported_date)::DATE AS report_month,
    region,
    COUNT(ore_id) AS total_ores,
    SUM(CASE WHEN severity IN ('Critical', 'High') THEN 1 ELSE 0 END) AS high_critical_ores,
    SUM(CASE WHEN remediation_status <> 'Closed - Remediated' THEN 1 ELSE 0 END) AS open_issues,
    SUM(sla_breached_flag) AS sla_breached_count,
    ROUND(100.0 * SUM(sla_breached_flag) / NULLIF(COUNT(ore_id), 0), 2) AS sla_breach_rate_pct,
    ROUND(AVG(days_open), 1) AS avg_resolution_or_aging_days,
    ROUND(SUM(financial_exposure_usd), 2) AS total_financial_exposure_usd,
    ROUND(100.0 * SUM(automated_detection_flag) / NULLIF(COUNT(ore_id), 0), 2) AS auto_detection_rate_pct
FROM fact_operational_risk_events
GROUP BY 1, 2
ORDER BY 1 DESC, 2;

-- VIEW 2: Open Issue Aging & Remediation Prioritization Tracker
CREATE OR REPLACE VIEW vw_open_issue_aging AS
SELECT
    o.ore_id,
    o.issue_id,
    o.region,
    m.merchant_name,
    m.merchant_tier,
    o.risk_category,
    o.root_cause,
    o.severity,
    o.remediation_status,
    o.reported_date,
    o.sla_target_days,
    o.days_open,
    (o.days_open - o.sla_target_days) AS days_past_sla,
    CASE
        WHEN o.days_open <= 15 THEN '0-15 Days (Current)'
        WHEN o.days_open BETWEEN 16 AND 30 THEN '16-30 Days (Watch)'
        WHEN o.days_open BETWEEN 31 AND 60 THEN '31-60 Days (Escalated)'
        ELSE '60+ Days (Critical Backlog)'
    END AS aging_bucket,
    o.financial_exposure_usd
FROM fact_operational_risk_events o
JOIN dim_merchants m ON o.merchant_id = m.merchant_id
WHERE o.remediation_status <> 'Closed - Remediated';

-- VIEW 3: Thematic Root-Cause & Pareto Concentration Analysis
CREATE OR REPLACE VIEW vw_root_cause_pareto AS
WITH cause_summary AS (
    SELECT
        risk_category,
        root_cause,
        COUNT(ore_id) AS incident_count,
        SUM(CASE WHEN severity = 'Critical' THEN 1 ELSE 0 END) AS critical_count,
        ROUND(SUM(financial_exposure_usd), 2) AS exposure_usd,
        ROUND(100.0 * SUM(sla_breached_flag) / NULLIF(COUNT(ore_id), 0), 2) AS breach_pct
    FROM fact_operational_risk_events
    GROUP BY 1, 2
)
SELECT
    *,
    ROUND(
        100.0 * SUM(exposure_usd) OVER (ORDER BY exposure_usd DESC)
        / NULLIF(SUM(exposure_usd) OVER (), 0),
        2
    ) AS cumulative_exposure_pct
FROM cause_summary
ORDER BY exposure_usd DESC;

-- VIEW 4: Cross-Domain PRSA / RCSA Control Effectiveness vs. Live ORE Volume
CREATE OR REPLACE VIEW vw_rcsa_control_correlation AS
SELECT
    r.assessment_quarter,
    r.region,
    r.control_id,
    r.control_name,
    r.mapped_risk_category,
    r.design_effectiveness,
    r.operating_effectiveness,
    r.residual_risk_rating,
    r.control_automation_pct,
    COUNT(o.ore_id) AS linked_ore_count,
    COALESCE(SUM(o.sla_breached_flag), 0) AS linked_sla_breaches,
    COALESCE(ROUND(SUM(o.financial_exposure_usd), 2), 0) AS linked_exposure_usd
FROM fact_rcsa_controls r
LEFT JOIN fact_operational_risk_events o
    ON r.region = o.region
    AND r.mapped_risk_category = o.risk_category
    AND r.assessment_quarter = (
        EXTRACT(YEAR FROM o.reported_date)::TEXT || '-Q' || EXTRACT(QUARTER FROM o.reported_date)::TEXT
    )
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9
ORDER BY r.assessment_quarter DESC, linked_exposure_usd DESC;

-- Quick Test Query: Verify Views Return Data
SELECT * FROM vw_monthly_risk_scorecard LIMIT 10;
SELECT * FROM vw_root_cause_pareto LIMIT 10;