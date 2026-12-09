
-- =============================================
-- Project: HealthGuard AI
-- File: views.sql
-- Purpose: Unified Healthcare Claims View
-- Database: PostgreSQL
-- =============================================

-- =============================================
-- Project: HealthGuard AI
-- File: views.sql
-- Purpose: Unified Healthcare Claims View
-- Database: PostgreSQL
-- =============================================

BEGIN;

-- SECTION 1: CREATE UNIFIED CLAIMS VIEW

CREATE OR REPLACE VIEW all_claims AS

SELECT
    claimid,
    provider,
    beneid,
    'inpatient' AS claim_type,

    CAST(claimstartdt AS DATE) AS claimstartdt,
    CAST(claimenddt AS DATE) AS claimenddt,

    inscclaimamtreimbursed AS reimbursement_amount,
    deductibleamtpaid AS deductible_amount,

    attendingphysician,
    operatingphysician,
    otherphysician,

    clmadmitdiagnosiscode,

    clmdiagnosiscode_1,
    clmdiagnosiscode_2,
    clmdiagnosiscode_3,
    clmdiagnosiscode_4,
    clmdiagnosiscode_5,
    clmdiagnosiscode_6,
    clmdiagnosiscode_7,
    clmdiagnosiscode_8,
    clmdiagnosiscode_9,
    clmdiagnosiscode_10,

    clmprocedurecode_1,
    clmprocedurecode_2,
    clmprocedurecode_3,
    clmprocedurecode_4,
    clmprocedurecode_5,
    clmprocedurecode_6,

    CAST(admissiondt AS DATE) AS admissiondt,
    CAST(dischargedt AS DATE) AS dischargedt,
    CAST(diagnosisgroupcode AS TEXT) AS diagnosisgroupcode,

    CAST(claimenddt AS DATE)
        - CAST(claimstartdt AS DATE) + 1
        AS claim_duration_days,

    CASE
        WHEN deductibleamtpaid IS NULL THEN 1
        ELSE 0
    END AS missing_deductible_flag,

    CASE
        WHEN inscclaimamtreimbursed = 0 THEN 1
        ELSE 0
    END AS zero_reimbursement_flag

FROM inpatient_claims

UNION ALL

SELECT
    claimid,
    provider,
    beneid,
    'outpatient' AS claim_type,

    CAST(claimstartdt AS DATE),
    CAST(claimenddt AS DATE),

    inscclaimamtreimbursed,
    deductibleamtpaid,

    attendingphysician,
    operatingphysician,
    otherphysician,

    clmadmitdiagnosiscode,

    clmdiagnosiscode_1,
    clmdiagnosiscode_2,
    clmdiagnosiscode_3,
    clmdiagnosiscode_4,
    clmdiagnosiscode_5,
    clmdiagnosiscode_6,
    clmdiagnosiscode_7,
    clmdiagnosiscode_8,
    clmdiagnosiscode_9,
    clmdiagnosiscode_10,

    clmprocedurecode_1,
    clmprocedurecode_2,
    clmprocedurecode_3,
    clmprocedurecode_4,
    clmprocedurecode_5,
    clmprocedurecode_6,

    CAST(NULL AS DATE),
    CAST(NULL AS DATE),
    CAST(NULL AS TEXT),

    CAST(claimenddt AS DATE)
        - CAST(claimstartdt AS DATE) + 1,

    CASE
        WHEN deductibleamtpaid IS NULL THEN 1
        ELSE 0
    END,

    CASE
        WHEN inscclaimamtreimbursed = 0 THEN 1
        ELSE 0
    END

FROM outpatient_claims;


-- SECTION 2: RECORD COUNT VALIDATION

SELECT
    COUNT(*) AS total_claims,
    COUNT(DISTINCT claimid) AS unique_claims,
    COUNT(*) - COUNT(DISTINCT claimid)
        AS duplicate_claim_ids
FROM all_claims;


-- SECTION 3: CLAIM TYPE DISTRIBUTION

SELECT
    claim_type,
    COUNT(*) AS total_claims,

    CONCAT(
        ROUND(
            100.0 * COUNT(*) /
            SUM(COUNT(*)) OVER (),
            2
        ),
        '%'
    ) AS percentage

FROM all_claims
GROUP BY claim_type
ORDER BY total_claims DESC;


-- SECTION 4: FINANCIAL AND DATE VALIDATION

SELECT
    claim_type,

    COUNT(*) AS total_claims,

    SUM(missing_deductible_flag)
        AS missing_deductibles,

    SUM(zero_reimbursement_flag)
        AS zero_reimbursement_claims,

    MIN(claim_duration_days)
        AS minimum_duration_days,

    MAX(claim_duration_days)
        AS maximum_duration_days,

    ROUND(
        AVG(claim_duration_days),
        2
    ) AS average_duration_days

FROM all_claims
GROUP BY claim_type
ORDER BY claim_type;


-- SECTION 5: FINANCIAL RECONCILIATION

WITH source_totals AS (

    SELECT
        (SELECT SUM(inscclaimamtreimbursed)
         FROM inpatient_claims)
        +
        (SELECT SUM(inscclaimamtreimbursed)
         FROM outpatient_claims)
        AS source_reimbursement

),

view_totals AS (

    SELECT
        SUM(reimbursement_amount)
            AS view_reimbursement
    FROM all_claims

)

SELECT
    source_reimbursement,
    view_reimbursement,

    source_reimbursement - view_reimbursement
        AS reimbursement_difference

FROM source_totals
CROSS JOIN view_totals;


-- SECTION 6: PROVIDER COVERAGE

SELECT
    COUNT(DISTINCT provider) AS unique_providers,
    COUNT(DISTINCT beneid) AS unique_beneficiaries
FROM all_claims;


-- SECTION 7: SAMPLE RECORDS

SELECT
    claimid,
    provider,
    claim_type,
    reimbursement_amount,
    deductible_amount,
    claim_duration_days,
    missing_deductible_flag,
    zero_reimbursement_flag
FROM all_claims
ORDER BY claimid
LIMIT 5;

COMMIT;

-- END OF UNIFIED CLAIMS VIEW