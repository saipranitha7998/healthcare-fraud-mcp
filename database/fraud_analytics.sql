
-- =============================================
-- Project: HealthGuard AI
-- File: fraud_analytics.sql
-- Purpose: Healthcare Fraud Risk Analytics
-- Database: PostgreSQL
-- =============================================


-- FRA-001: PROVIDER BILLING VOLUME

SELECT
    provider,
    COUNT(*) AS total_claims,

    COUNT(DISTINCT beneid)
        AS unique_beneficiaries,

    COUNT(CASE
        WHEN claim_type = 'inpatient' THEN 1
    END) AS inpatient_claims,

    COUNT(CASE
        WHEN claim_type = 'outpatient' THEN 1
    END) AS outpatient_claims,

    ROUND(
        CAST(COUNT(*) AS NUMERIC) /
        NULLIF(COUNT(DISTINCT beneid), 0),
        2
    ) AS claims_per_beneficiary

FROM all_claims
GROUP BY provider
ORDER BY total_claims DESC, provider
LIMIT 10;


-- FRA-002: PROVIDER REIMBURSEMENT ANALYSIS

SELECT
    provider,
    COUNT(*) AS total_claims,

    ROUND(
        CAST(SUM(reimbursement_amount) AS NUMERIC),
        2
    ) AS total_reimbursement,

    ROUND(
        CAST(AVG(reimbursement_amount) AS NUMERIC),
        2
    ) AS average_reimbursement,

    MAX(reimbursement_amount)
        AS maximum_reimbursement,

    CONCAT(
        ROUND(
            100.0 * CAST(SUM(reimbursement_amount) AS NUMERIC) /
            NULLIF(
                SUM(SUM(reimbursement_amount)) OVER (),
                0
            ),
            2
        ),
        '%'
    ) AS reimbursement_percentage

FROM all_claims
GROUP BY provider
ORDER BY total_reimbursement DESC, provider
LIMIT 10;


-- FRA-003: REPEATED BENEFICIARY BILLING

SELECT
    provider,
    beneid AS beneficiary_id,

    COUNT(*) AS total_claims,

    ROUND(
        CAST(SUM(reimbursement_amount) AS NUMERIC),
        2
    ) AS total_reimbursement,

    MIN(claimstartdt) AS first_claim_date,

    MAX(claimenddt) AS last_claim_date

FROM all_claims
GROUP BY provider, beneid
HAVING COUNT(*) >= 10
ORDER BY total_claims DESC, provider, beneid
LIMIT 10;

-- =============================================
-- FRA-004: UNUSUAL CLAIM DURATION
-- =============================================

WITH duration_thresholds AS (
    SELECT
        claim_type,
        PERCENTILE_CONT(0.95)
            WITHIN GROUP (
                ORDER BY claim_duration_days
            ) AS duration_threshold
    FROM all_claims
    GROUP BY claim_type
)

SELECT
    c.provider,
    c.claim_type,

    COUNT(*) AS total_claims,

    ROUND(
        AVG(c.claim_duration_days),
        2
    ) AS average_duration_days,

    MAX(c.claim_duration_days)
        AS maximum_duration_days,

    t.duration_threshold,

    COUNT(CASE
        WHEN c.claim_duration_days >
             t.duration_threshold
        THEN 1
    END) AS unusual_duration_claims,

    CONCAT(
        ROUND(
            100.0 * COUNT(CASE
                WHEN c.claim_duration_days >
                     t.duration_threshold
                THEN 1
            END) / COUNT(*),
            2
        ),
        '%'
    ) AS unusual_duration_percentage

FROM all_claims c

JOIN duration_thresholds t
    ON c.claim_type = t.claim_type

GROUP BY
    c.provider,
    c.claim_type,
    t.duration_threshold

HAVING COUNT(*) >= 20

ORDER BY unusual_duration_claims DESC,
         c.provider,
         c.claim_type

LIMIT 10;


-- =============================================
-- FRA-005: POTENTIAL DUPLICATE BILLING
-- =============================================

WITH repeated_claims AS (
    SELECT
        provider,
        beneid,
        claim_type,
        claimstartdt,
        claimenddt,
        reimbursement_amount,
        clmdiagnosiscode_1,
        clmprocedurecode_1,

        COUNT(*) AS matching_claims

    FROM all_claims

    GROUP BY
        provider,
        beneid,
        claim_type,
        claimstartdt,
        claimenddt,
        reimbursement_amount,
        clmdiagnosiscode_1,
        clmprocedurecode_1

    HAVING COUNT(*) > 1
)

SELECT
    provider,

    COUNT(*) AS repeated_billing_groups,

    SUM(matching_claims)
        AS total_matching_claims,

    SUM(matching_claims - 1)
        AS potential_extra_claims,

    ROUND(
        CAST(
            SUM(
                (matching_claims - 1)
                * reimbursement_amount
            ) AS NUMERIC
        ),
        2
    ) AS potential_extra_reimbursement

FROM repeated_claims

GROUP BY provider

ORDER BY potential_extra_reimbursement DESC,
         provider

LIMIT 10;


-- =============================================
-- FRA-006: PHYSICIAN UTILIZATION ANALYSIS
-- =============================================

WITH physician_activity AS (
    SELECT
        provider,
        attendingphysician,

        COUNT(*) AS physician_claims,

        SUM(reimbursement_amount)
            AS physician_reimbursement

    FROM all_claims

    WHERE attendingphysician IS NOT NULL

    GROUP BY
        provider,
        attendingphysician
),

provider_activity AS (
    SELECT
        *,

        SUM(physician_claims) OVER (
            PARTITION BY provider
        ) AS claims_with_attending_physician,

        COUNT(*) OVER (
            PARTITION BY provider
        ) AS unique_attending_physicians,

        ROW_NUMBER() OVER (
            PARTITION BY provider
            ORDER BY physician_claims DESC,
                     attendingphysician
        ) AS physician_rank

    FROM physician_activity
)

SELECT
    provider,
    attendingphysician,

    unique_attending_physicians,

    claims_with_attending_physician,

    physician_claims,

    ROUND(
        CAST(physician_reimbursement AS NUMERIC),
        2
    ) AS physician_reimbursement,

    CONCAT(
        ROUND(
            100.0 * physician_claims /
            claims_with_attending_physician,
            2
        ),
        '%'
    ) AS physician_claim_percentage

FROM provider_activity

WHERE physician_rank = 1
  AND claims_with_attending_physician >= 20

ORDER BY
    CAST(physician_claims AS NUMERIC)
        / claims_with_attending_physician DESC,
    physician_claims DESC,
    provider

LIMIT 10;
-- =============================================
-- FRA-007: MONTHLY BILLING ANOMALIES
-- =============================================

WITH monthly_billing AS (
    SELECT
        provider,
        claim_type,

        CAST(
            DATE_TRUNC('month', claimstartdt)
            AS DATE
        ) AS billing_month,

        COUNT(*) AS monthly_claims,

        SUM(reimbursement_amount)
            AS monthly_reimbursement

    FROM all_claims

    WHERE claimstartdt >= DATE '2009-01-01'
      AND claimstartdt < DATE '2010-01-01'

    GROUP BY
        provider,
        claim_type,
        DATE_TRUNC('month', claimstartdt)
),

monthly_comparison AS (
    SELECT
        *,

        LAG(billing_month) OVER (
            PARTITION BY provider, claim_type
            ORDER BY billing_month
        ) AS previous_month,

        LAG(monthly_claims) OVER (
            PARTITION BY provider, claim_type
            ORDER BY billing_month
        ) AS previous_month_claims

    FROM monthly_billing
)

SELECT
    provider,
    claim_type,
    billing_month,
    previous_month_claims,
    monthly_claims,

    ROUND(
        CAST(monthly_reimbursement AS NUMERIC),
        2
    ) AS monthly_reimbursement,

    CONCAT(
        ROUND(
            100.0 *
            (monthly_claims - previous_month_claims)
            / NULLIF(previous_month_claims, 0),
            2
        ),
        '%'
    ) AS claim_growth_percentage

FROM monthly_comparison

WHERE previous_month_claims >= 10

  AND billing_month =
      previous_month + INTERVAL '1 month'

  AND monthly_claims >=
      2 * previous_month_claims

ORDER BY
    CAST(monthly_claims AS NUMERIC)
        / previous_month_claims DESC,
    provider,
    claim_type,
    billing_month

LIMIT 10;
-- =============================================
-- FRA-008: ZERO REIMBURSEMENT PATTERNS
-- =============================================

SELECT
    provider,
    claim_type,

    COUNT(*) AS total_claims,

    SUM(zero_reimbursement_flag)
        AS zero_reimbursement_claims,

    COUNT(CASE
        WHEN reimbursement_amount > 0
        THEN 1
    END) AS positive_reimbursement_claims,

    CONCAT(
        ROUND(
            100.0 * SUM(zero_reimbursement_flag)
            / NULLIF(COUNT(*), 0),
            2
        ),
        '%'
    ) AS zero_reimbursement_percentage,

    ROUND(
        CAST(SUM(reimbursement_amount) AS NUMERIC),
        2
    ) AS total_reimbursement,

    ROUND(
        CAST(AVG(reimbursement_amount) AS NUMERIC),
        2
    ) AS average_reimbursement

FROM all_claims

GROUP BY provider, claim_type

HAVING COUNT(*) >= 20
   AND SUM(zero_reimbursement_flag) > 0

ORDER BY
    CAST(SUM(zero_reimbursement_flag) AS NUMERIC)
        / COUNT(*) DESC,
    provider,
    claim_type

LIMIT 10;
-- =============================================
-- FRA-009: STATISTICAL REIMBURSEMENT OUTLIERS
-- =============================================

WITH reimbursement_thresholds AS (

    SELECT
        claim_type,

        PERCENTILE_CONT(0.99)
            WITHIN GROUP (
                ORDER BY reimbursement_amount
            ) AS reimbursement_p99

    FROM all_claims

    GROUP BY claim_type

)

SELECT
    c.provider,
    c.claim_type,

    COUNT(*) AS total_claims,

    ROUND(
        CAST(t.reimbursement_p99 AS NUMERIC),
        2
    ) AS reimbursement_threshold,

    ROUND(
        CAST(AVG(c.reimbursement_amount) AS NUMERIC),
        2
    ) AS average_reimbursement,

    MAX(c.reimbursement_amount)
        AS maximum_reimbursement,

    COUNT(CASE
        WHEN c.reimbursement_amount >
             t.reimbursement_p99
        THEN 1
    END) AS high_reimbursement_claims,

    ROUND(
        CAST(
            SUM(CASE
                WHEN c.reimbursement_amount >
                     t.reimbursement_p99
                THEN c.reimbursement_amount
                ELSE 0
            END) AS NUMERIC
        ),
        2
    ) AS high_claim_reimbursement,

    CONCAT(
        ROUND(
            100.0 * COUNT(CASE
                WHEN c.reimbursement_amount >
                     t.reimbursement_p99
                THEN 1
            END) / NULLIF(COUNT(*), 0),
            2
        ),
        '%'
    ) AS outlier_percentage

FROM all_claims c

JOIN reimbursement_thresholds t
    ON c.claim_type = t.claim_type

GROUP BY
    c.provider,
    c.claim_type,
    t.reimbursement_p99

HAVING COUNT(*) >= 20

AND COUNT(CASE
    WHEN c.reimbursement_amount >
         t.reimbursement_p99
    THEN 1
END) > 0

ORDER BY
    high_reimbursement_claims DESC,
    c.provider,
    c.claim_type

LIMIT 10;
-- =============================================
-- FRA-010: PROVIDER RISK INDICATOR SUMMARY
-- =============================================

WITH risk_thresholds AS (

    SELECT
        claim_type,

        PERCENTILE_CONT(0.95)
            WITHIN GROUP (
                ORDER BY claim_duration_days
            ) AS duration_p95,

        PERCENTILE_CONT(0.99)
            WITHIN GROUP (
                ORDER BY reimbursement_amount
            ) AS reimbursement_p99

    FROM all_claims

    GROUP BY claim_type
),

provider_summary AS (

    SELECT
        c.provider,

        COUNT(*) AS total_claims,

        COUNT(DISTINCT c.beneid)
            AS unique_beneficiaries,

        COUNT(CASE
            WHEN c.claim_type = 'inpatient'
            THEN 1
        END) AS inpatient_claims,

        COUNT(CASE
            WHEN c.claim_type = 'outpatient'
            THEN 1
        END) AS outpatient_claims,

        SUM(c.reimbursement_amount)
            AS total_reimbursement,

        AVG(c.reimbursement_amount)
            AS average_reimbursement,

        MAX(c.reimbursement_amount)
            AS maximum_reimbursement,

        AVG(c.claim_duration_days)
            AS average_duration_days,

        SUM(c.zero_reimbursement_flag)
            AS zero_reimbursement_claims,

        SUM(c.missing_deductible_flag)
            AS missing_deductible_claims,

        COUNT(DISTINCT c.attendingphysician)
            AS unique_attending_physicians,

        COUNT(CASE
            WHEN c.claim_duration_days >
                 t.duration_p95
            THEN 1
        END) AS unusual_duration_claims,

        COUNT(CASE
            WHEN c.reimbursement_amount >
                 t.reimbursement_p99
            THEN 1
        END) AS high_reimbursement_claims

    FROM all_claims c

    JOIN risk_thresholds t
        ON c.claim_type = t.claim_type

    GROUP BY c.provider

)

SELECT
    provider,
    total_claims,
    unique_beneficiaries,

    ROUND(
        CAST(total_claims AS NUMERIC) /
        NULLIF(unique_beneficiaries, 0),
        2
    ) AS claims_per_beneficiary,

    inpatient_claims,
    outpatient_claims,

    ROUND(
        CAST(total_reimbursement AS NUMERIC),
        2
    ) AS total_reimbursement,

    ROUND(
        CAST(average_reimbursement AS NUMERIC),
        2
    ) AS average_reimbursement,

    maximum_reimbursement,

    ROUND(
        average_duration_days,
        2
    ) AS average_duration_days,

    unique_attending_physicians,

    zero_reimbursement_claims,

    CONCAT(
        ROUND(
            100.0 * zero_reimbursement_claims /
            NULLIF(total_claims, 0),
            2
        ),
        '%'
    ) AS zero_reimbursement_percentage,

    missing_deductible_claims,

    unusual_duration_claims,

    CONCAT(
        ROUND(
            100.0 * unusual_duration_claims /
            NULLIF(total_claims, 0),
            2
        ),
        '%'
    ) AS unusual_duration_percentage,

    high_reimbursement_claims,

    CONCAT(
        ROUND(
            100.0 * high_reimbursement_claims /
            NULLIF(total_claims, 0),
            2
        ),
        '%'
    ) AS high_reimbursement_percentage,

    COUNT(*) OVER () AS providers_analyzed

FROM provider_summary

ORDER BY total_reimbursement DESC,
         provider

LIMIT 10;

-- END OF HEALTHCARE FRAUD ANALYTICS