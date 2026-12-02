-- =====================================================
-- 02_load_data.sql
-- Purpose: Load cleaned CSV (from Python) into Snowflake
-- Source file: diabetic_data_cleaned.csv (101,766 rows x 50 columns)
-- Flow: Stage -> File format -> Table -> COPY INTO -> Validate
-- =====================================================

-- File format used only to detect schema (reads header)

CREATE OR REPLACE FILE FORMAT HEALTHCARE_ANALYTICS.SOURCE_DATA.CSV_FORMAT
  TYPE = CSV
  PARSE_HEADER = TRUE
  FIELD_OPTIONALLY_ENCLOSED_BY = '"';

-- Detect column names and data types from the CSV

SELECT *
FROM TABLE(
  INFER_SCHEMA(
    LOCATION => '@HEALTHCARE_ANALYTICS.SOURCE_DATA.HEALTHCARE_CSV_STAGE/diabetic_data_cleaned.csv',
    FILE_FORMAT => 'HEALTHCARE_ANALYTICS.SOURCE_DATA.CSV_FORMAT'
  )
);


-- Create source table with clean column names

CREATE OR REPLACE TABLE HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED (
  encounter_id                NUMBER(10,0),
  patient_nbr                 NUMBER(10,0),
  race                        VARCHAR,
  gender                      VARCHAR,
  age                         VARCHAR,
  admission_type_id           INT,
  discharge_disposition_id    INT,
  admission_source_id         INT,
  time_in_hospital            INT,
  payer_code                  VARCHAR,
  medical_specialty           VARCHAR,
  num_lab_procedures          INT,
  num_procedures              INT,
  num_medications             INT,
  number_outpatient           INT,
  number_emergency            INT,
  number_inpatient            INT,
  diag_1                      VARCHAR,
  diag_2                      VARCHAR,
  diag_3                      VARCHAR,
  number_diagnoses            INT,
  max_glu_serum               VARCHAR,
  a1c_result                  VARCHAR,
  metformin                   VARCHAR,
  repaglinide                 VARCHAR,
  nateglinide                 VARCHAR,
  chlorpropamide              VARCHAR,
  glimepiride                 VARCHAR,
  acetohexamide               VARCHAR,
  glipizide                   VARCHAR,
  glyburide                   VARCHAR,
  tolbutamide                 VARCHAR,
  pioglitazone                VARCHAR,
  rosiglitazone               VARCHAR,
  acarbose                    VARCHAR,
  miglitol                    VARCHAR,
  troglitazone                VARCHAR,
  tolazamide                  VARCHAR,
  insulin                     VARCHAR,
  glyburide_metformin         VARCHAR,
  glipizide_metformin         VARCHAR,
  glimepiride_pioglitazone    VARCHAR,
  metformin_rosiglitazone     VARCHAR,
  metformin_pioglitazone      VARCHAR,
  med_change                  VARCHAR,
  diabetes_med                BOOLEAN,
  readmitted                  VARCHAR,
  admission_type              VARCHAR,
  discharge_disposition       VARCHAR,
  admission_source            VARCHAR
);


SHOW TABLES IN SCHEMA HEALTHCARE_ANALYTICS.SOURCE_DATA;

DESCRIBE TABLE HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED;

-- File format for loading (skips header row)

CREATE OR REPLACE FILE FORMAT HEALTHCARE_ANALYTICS.SOURCE_DATA.CSV_LOAD_FORMAT
  TYPE = CSV
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"';


-- Load data from stage into table

  COPY INTO HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
FROM @HEALTHCARE_ANALYTICS.SOURCE_DATA.HEALTHCARE_CSV_STAGE/diabetic_data_cleaned.csv
FILE_FORMAT = (FORMAT_NAME = 'HEALTHCARE_ANALYTICS.SOURCE_DATA.CSV_LOAD_FORMAT');

-- Validate: row count should be 101,766

SELECT COUNT(*) FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED;


SELECT
  COUNT(*) AS total_encounters,
  COUNT(DISTINCT patient_nbr) AS unique_patients
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED;


SELECT *
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
LIMIT 5;

SELECT
  COUNT_IF(encounter_id IS NULL) AS null_encounter_id,
  COUNT_IF(patient_nbr IS NULL) AS null_patient_nbr,
  COUNT_IF(readmitted IS NULL) AS null_readmitted,
  COUNT_IF(age IS NULL) AS null_age,
  COUNT_IF(gender IS NULL) AS null_gender
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED;



SELECT COUNT(*) AS patients_with_conflict
FROM (
  SELECT patient_nbr
  FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
  GROUP BY patient_nbr
  HAVING COUNT(DISTINCT race) > 1 OR COUNT(DISTINCT gender) > 1
);


SELECT
  COUNT_IF(race_n > 1) AS race_conflicts,
  COUNT_IF(gender_n > 1) AS gender_conflicts
FROM (
  SELECT
    patient_nbr,
    COUNT(DISTINCT race) AS race_n,
    COUNT(DISTINCT gender) AS gender_n
  FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
  GROUP BY patient_nbr
);


SELECT
  patient_nbr,
  LISTAGG(DISTINCT race, ', ') WITHIN GROUP (ORDER BY race) AS races_found
FROM HEALTHCARE_ANALYTICS.SOURCE_DATA.DIABETIC_CLEANED
GROUP BY patient_nbr
HAVING COUNT(DISTINCT race) > 1
LIMIT 10;