
-- =============================================
-- Project: HealthGuard AI
-- File: data_validation.sql
-- Purpose: Healthcare Data Quality Validation
-- Database: PostgreSQL
-- =============================================


-- =============================================
-- SECTION 1: FINANCIAL DATA VALIDATION
-- =============================================

WITH combined_claims AS (

    SELECT
        'inpatient' AS claim_type,
        inscclaimamtreimbursed,
        deductibleamtpaid
    FROM inpatient_claims

    UNION ALL

    SELECT
        'outpatient' AS claim_type,
        inscclaimamtreimbursed,
        deductibleamtpaid
    FROM outpatient_claims

)

SELECT
    claim_type,

    COUNT(*) AS total_claims,

    COUNT(CASE
        WHEN inscclaimamtreimbursed < 0
        THEN 1
    END) AS negative_reimbursement,

    COUNT(CASE
        WHEN inscclaimamtreimbursed IS NULL
        THEN 1
    END) AS missing_reimbursement,

    COUNT(CASE
        WHEN deductibleamtpaid < 0
        THEN 1
    END) AS negative_deductible,

    COUNT(CASE
        WHEN deductibleamtpaid IS NULL
        THEN 1
    END) AS missing_deductible,

    COUNT(CASE
        WHEN inscclaimamtreimbursed = 0
        THEN 1
    END) AS zero_reimbursement

FROM combined_claims
GROUP BY claim_type
ORDER BY claim_type;


-- =============================================
-- SECTION 2: CLAIM DATE VALIDATION
-- =============================================

WITH combined_claims AS (

    SELECT
        'inpatient' AS claim_type,
        claimstartdt,
        claimenddt
    FROM inpatient_claims

    UNION ALL

    SELECT
        'outpatient' AS claim_type,
        claimstartdt,
        claimenddt
    FROM outpatient_claims

)

SELECT
    claim_type,

    COUNT(*) AS total_claims,

    COUNT(CASE
        WHEN claimstartdt IS NULL
        THEN 1
    END) AS missing_start_date,

    COUNT(CASE
        WHEN claimenddt IS NULL
        THEN 1
    END) AS missing_end_date,

    COUNT(CASE
        WHEN claimenddt < claimstartdt
        THEN 1
    END) AS invalid_date_range,

    MIN(claimstartdt) AS earliest_claim,

    MAX(claimenddt) AS latest_claim

FROM combined_claims
GROUP BY claim_type
ORDER BY claim_type;


-- =============================================
-- SECTION 3: CLASS IMBALANCE VALIDATION
-- =============================================

SELECT
    potentialfraud AS fraud_status,
    COUNT(*) AS total_providers,
    CONCAT(
        ROUND(
            100.0 * COUNT(*) /
            SUM(COUNT(*)) OVER (),
            2
        ),
        '%'
    ) AS percentage
FROM providers
GROUP BY potentialfraud
ORDER BY total_providers DESC;


-- =============================================
-- SECTION 4: TARGET LABEL QUALITY VALIDATION
-- =============================================

SELECT
    COUNT(*) AS total_providers,

    COUNT(CASE
        WHEN potentialfraud IS NULL
        THEN 1
    END) AS missing_labels,

    COUNT(CASE
        WHEN potentialfraud = 'Yes'
        THEN 1
    END) AS potential_fraud_providers,

    COUNT(CASE
        WHEN potentialfraud = 'No'
        THEN 1
    END) AS non_fraud_labeled_providers,

    COUNT(CASE
        WHEN potentialfraud IS NOT NULL
        AND potentialfraud NOT IN ('Yes', 'No')
        THEN 1
    END) AS invalid_labels

FROM providers;


-- =============================================
-- SECTION 5: CLASS IMBALANCE RATIO
-- =============================================

SELECT

    COUNT(CASE
        WHEN potentialfraud = 'No'
        THEN 1
    END) AS majority_class,

    COUNT(CASE
        WHEN potentialfraud = 'Yes'
        THEN 1
    END) AS minority_class,

    ROUND(
        1.0 * COUNT(CASE
            WHEN potentialfraud = 'No'
            THEN 1
        END)
        /
        NULLIF(
            COUNT(CASE
                WHEN potentialfraud = 'Yes'
                THEN 1
            END),
            0
        ),
        2
    ) AS imbalance_ratio

FROM providers;


-- =============================================
-- END OF DATA VALIDATION
-- =============================================
