
-- =====================================================
-- 03_data_modeling.sql
-- Project: Healthcare Readmission & Utilization Intelligence
-- Purpose: Build dimension and fact tables in Snowflake
-- Source: HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
-- =====================================================


-- =====================================================
-- 1. DIM_ADMISSION
-- Purpose:
-- Identify unique admission and discharge combinations
-- before creating the admission dimension.
--
-- Why:
-- The source contains repeated admission combinations
-- across multiple hospital encounters. We need distinct
-- combinations to build a reusable dimension table.
-- =====================================================

SELECT DISTINCT
    admission_type_id,
    admission_type,
    admission_source_id,
    admission_source,
    discharge_disposition_id,
    discharge_disposition
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
ORDER BY
    admission_type_id,
    admission_source_id,
    discharge_disposition_id;



CREATE TABLE HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_ADMISSION AS

SELECT
    ROW_NUMBER() OVER (
        ORDER BY
            admission_type_id,
            admission_source_id,
            discharge_disposition_id
    ) AS admission_key,

    admission_type_id,
    admission_type,
    admission_source_id,
    admission_source,
    discharge_disposition_id,
    discharge_disposition

FROM (
    SELECT DISTINCT
        admission_type_id,
        admission_type,
        admission_source_id,
        admission_source,
        discharge_disposition_id,
        discharge_disposition
    FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
);


-- Verify DIM_ADMISSION
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT admission_key) AS unique_admission_keys
FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_ADMISSION;


-- =====================================================
-- 2. DIAGNOSIS EXPLORATION
-- Purpose: Understand the distinct diagnosis codes
--          recorded across the three diagnosis columns.
-- =====================================================

SELECT
    'Primary Diagnosis' AS diagnosis_type,
    COUNT(DISTINCT diag_1) AS unique_codes
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED

UNION ALL

SELECT
    'Secondary Diagnosis',
    COUNT(DISTINCT diag_2)
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED

UNION ALL

SELECT
    'Additional Diagnosis',
    COUNT(DISTINCT diag_3)
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED;



SELECT COUNT(DISTINCT diagnosis_code) AS total_unique_codes
FROM (
    SELECT diag_1 AS diagnosis_code
    FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED

    UNION

    SELECT diag_2
    FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED

    UNION

    SELECT diag_3
    FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
);


-- =====================================================
-- 3. DIM_DIAGNOSIS
-- Purpose: Create a reusable dimension containing
--          all unique diagnosis codes.
-- Grain: One row per unique diagnosis code.
-- =====================================================

CREATE TABLE HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS AS

SELECT
    ROW_NUMBER() OVER (
        ORDER BY diagnosis_code
    ) AS diagnosis_key,
    diagnosis_code

FROM (
    SELECT diag_1 AS diagnosis_code
    FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED

    UNION

    SELECT diag_2
    FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED

    UNION

    SELECT diag_3
    FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
)
WHERE diagnosis_code IS NOT NULL;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT diagnosis_key) AS unique_keys,
    COUNT(DISTINCT diagnosis_code) AS unique_codes
FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS;



-- =====================================================
-- 4. FACT_ENCOUNTER
-- Purpose: Create the central encounter-level fact table.
-- Grain: One row per hospital encounter.
--
-- Dimension connections:
-- admission_key    -> DIM_ADMISSION
-- diagnosis_key_1  -> DIM_DIAGNOSIS (Primary)
-- diagnosis_key_2  -> DIM_DIAGNOSIS (Secondary)
-- diagnosis_key_3  -> DIM_DIAGNOSIS (Additional)
--
-- LEFT JOIN preserves encounters even when a lookup
-- does not find a matching dimension key.
-- =====================================================

CREATE TABLE HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER AS

SELECT
    -- Encounter and patient identifiers
    s.encounter_id,
    s.patient_nbr,

    -- Dimension keys
    a.admission_key,
    d1.diagnosis_key AS diagnosis_key_1,
    d2.diagnosis_key AS diagnosis_key_2,
    d3.diagnosis_key AS diagnosis_key_3,

    -- Encounter-level patient details
    s.race,
    s.gender,
    s.age,

    -- Hospital stay and utilization
    s.time_in_hospital,
    s.number_outpatient,
    s.number_emergency,
    s.number_inpatient,

    -- Clinical activity
    s.num_lab_procedures,
    s.num_procedures,
    s.num_medications,
    s.number_diagnoses,

    -- Other encounter information
    s.payer_code,
    s.medical_specialty,
    s.max_glu_serum,
    s.a1c_result,

    -- Medication details
    s.metformin,
    s.repaglinide,
    s.nateglinide,
    s.chlorpropamide,
    s.glimepiride,
    s.acetohexamide,
    s.glipizide,
    s.glyburide,
    s.tolbutamide,
    s.pioglitazone,
    s.rosiglitazone,
    s.acarbose,
    s.miglitol,
    s.troglitazone,
    s.tolazamide,
    s.insulin,
    s.glyburide_metformin,
    s.glipizide_metformin,
    s.glimepiride_pioglitazone,
    s.metformin_rosiglitazone,
    s.metformin_pioglitazone,
    s.med_change,
    s.diabetes_med,

    -- Readmission outcome
    s.readmitted

FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED s

-- Connect admission details
LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_ADMISSION a
    ON s.admission_type_id = a.admission_type_id
    AND s.admission_source_id = a.admission_source_id
    AND s.discharge_disposition_id = a.discharge_disposition_id

-- Connect primary diagnosis
LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d1
    ON s.diag_1 = d1.diagnosis_code

-- Connect secondary diagnosis
LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d2
    ON s.diag_2 = d2.diagnosis_code

-- Connect additional diagnosis
LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d3
    ON s.diag_3 = d3.diagnosis_code;


-- =====================================================
-- FACT_ENCOUNTER VALIDATION
-- Purpose: Check row count and encounter uniqueness.
-- =====================================================

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT encounter_id) AS unique_encounters,
    COUNT(DISTINCT patient_nbr) AS unique_patients
FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER;


-- =====================================================
-- DIMENSION KEY VALIDATION
-- Purpose: Identify encounters without matching
--          dimension records.
-- =====================================================

SELECT
    COUNT_IF(admission_key IS NULL) AS missing_admission_key,
    COUNT_IF(diagnosis_key_1 IS NULL) AS missing_primary_key,
    COUNT_IF(diagnosis_key_2 IS NULL) AS missing_secondary_key,
    COUNT_IF(diagnosis_key_3 IS NULL) AS missing_additional_key
FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER;

-- Final structural validation
SELECT
    COUNT(*) AS total_columns
FROM HEALTHCARE_ANALYTICS.INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'BUSINESS_ANALYTICS'
  AND TABLE_NAME = 'FACT_ENCOUNTER';



DESCRIBE TABLE
HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER;

SELECT
    COUNT(*) AS total_rows,
    COUNT(encounter_id) AS non_null_encounters,
    COUNT(patient_nbr) AS non_null_patients,
    COUNT(readmitted) AS non_null_readmission
FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER;
  