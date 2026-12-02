-- =====================================================
-- 1. OVERALL READMISSION PROFILE
-- =====================================================

-- Q1.1: Overall 30-Day Readmission Rate
--How many hospital encounters resulted in readmission within 30 days, and what percentage of all encounters does this represent?

SELECT
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS readmitted_within_30_days,
    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage
FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER;

-- Finding:
-- 11,357 encounters were recorded as readmitted within 30 days.
-- This represents 11.16% of all 101,766 encounters.


-- =====================================================

-- Q1.2: Distribution of Readmission Categories
-- How are hospital encounters distributed across the three readmission categories?

SELECT
    readmitted,
    COUNT(*) AS total_encounters,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS encounter_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY readmitted
ORDER BY total_encounters DESC;


-- Findings:
-- 53.91% of encounters had no recorded readmission.
-- 34.93% were readmitted after 30 days.
-- 11.16% were readmitted within 30 days.
-- 46.09% of encounters were recorded as readmitted either within or after 30 days.


-- =====================================================
-- 2. DEMOGRAPHIC ANALYSIS
-- =====================================================


-- =====================================================
-- Q2.1: Early Readmission by Age Group
-- How do early readmission rates differ across age groups?
-- =====================================================

SELECT
    age AS age_group,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,

    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY age
ORDER BY early_readmission_percentage DESC;

-- Findings:
-- 20-30 age group had the highest early readmission
-- percentage (14.24%).
-- 80-90 age group followed at 12.08%.
-- 50-60 age group had the lowest rate among the
-- larger age groups (9.67%).
-- The 0-10 group had a low rate (1.86%), but only
-- 161 encounters, so interpret cautiously.


-- =====================================================
-- Q2.2: Early Readmission by Gender
-- How do early readmission rates differ between male and female encounters?
-- =====================================================

SELECT
    gender,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,

    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY gender
ORDER BY early_readmission_percentage DESC;

-- Findings:
-- Female encounters had an early readmission rate of 11.25%.
-- Male encounters had an early readmission rate of 11.06%.
-- The difference was only 0.19 percentage points.
-- Only 3 encounters had Unknown gender, so this group
-- is too small for meaningful comparison.



-- =====================================================
-- Q2.3: Early Readmission by Race
-- How do early readmission rates differ across race groups?
-- =====================================================

SELECT
    race,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,

    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY race
ORDER BY early_readmission_percentage DESC;

-- Findings:
-- Caucasian encounters had the highest early readmission rate at 11.29%, closely followed by African American
-- encounters at 11.22%.
-- The difference between these groups was only 0.07 percentage points.
-- Smaller race groups should be interpreted cautiously.
-- These are observational comparisons, not causal findings.


-- =====================================================
-- 3. PREVIOUS HEALTHCARE UTILIZATION
-- =====================================================


-- =====================================================
-- Q3.1:
-- Do encounters with higher previous inpatient visit counts
-- have higher 30-day readmission rates?
-- =====================================================

SELECT
    number_inpatient AS previous_inpatient_visits,

    COUNT(*) AS total_encounters,

    COUNT_IF(readmitted = '<30') AS early_readmissions,

    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY number_inpatient
ORDER BY previous_inpatient_visits;

-- Findings:
-- Encounters with zero previous inpatient visits had
-- an early readmission rate of 8.44%.
-- The rate increased to 12.92% for encounters with
-- one previous inpatient visit.
-- A generally increasing pattern was observed as
-- previous inpatient utilization increased.
-- Higher visit-count groups had very small sample sizes,
-- so their percentages should be interpreted cautiously.
-- Previous utilization is associated with readmission;
-- this analysis does not establish causation.



-- =====================================================
-- Q3.2: Do encounters with higher previous emergency visit counts
-- have higher 30-day readmission rates?

-- =====================================================

SELECT
    number_emergency AS previous_emergency_visits,

    COUNT(*) AS total_encounters,

    COUNT_IF(readmitted = '<30') AS early_readmissions,

    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY number_emergency
ORDER BY previous_emergency_visits;

-- Findings:
-- Encounters with zero previous emergency visits had
-- an early readmission rate of 10.47%.
-- The rate increased to 14.35% with one previous visit
-- and 18.27% with two previous visits.
-- A generally higher rate was observed across groups
-- with more previous emergency visits, although the
-- increase was not consistent at every visit count.
-- Higher visit-count groups had small sample sizes.
-- These are associations, not evidence of causation.


-- =====================================================
-- Q3.3: Do encounters with higher previous outpatient visit counts
-- have higher 30-day readmission rates?
-- =====================================================

SELECT
    number_outpatient AS previous_outpatient_visits,

    COUNT(*) AS total_encounters,

    COUNT_IF(readmitted = '<30') AS early_readmissions,

    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY number_outpatient
ORDER BY previous_outpatient_visits;

-- Findings:
-- Encounters with zero previous outpatient visits had
-- an early readmission rate of 10.67%.
-- Encounters with one previous outpatient visit had
-- a rate of 13.92%.
-- Unlike inpatient and emergency utilization, outpatient
-- visits did not show a consistent increasing pattern.
-- Higher visit-count groups had small sample sizes.
-- These are observational associations, not causal findings.



-- =====================================================
-- 4. ADMISSION & DISCHARGE ANALYSIS
-- =====================================================


-- =====================================================
-- Q4.1: Early Readmission by Admission Type
-- How does the 30-day readmission rate vary across
-- different admission types?
-- =====================================================

SELECT
    a.admission_type,
    COUNT(*) AS total_encounters,
    COUNT_IF(f.readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(f.readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_ADMISSION a
    ON f.admission_key = a.admission_key

GROUP BY a.admission_type

ORDER BY early_readmission_percentage DESC;

-- Findings:
-- 1. Emergency admissions had the highest early readmission rate
--    among the main admission types (11.52%).
-- 2. Urgent admissions followed closely at 11.18%, a difference
--    of only 0.34 percentage points.
-- 3. Emergency admissions also had the highest volume, with
--    6,221 early readmissions across 53,990 encounters.
-- 4. Smaller categories had limited encounter counts, so their
--    percentages should be interpreted cautiously.

-- =====================================================
-- Q4.2: Early Readmission by Admission Source
-- Which admission sources have higher 30-day readmission rates?
-- =====================================================

SELECT
    a.admission_source,
    COUNT(*) AS total_encounters,
    COUNT_IF(f.readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(f.readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_ADMISSION a
    ON f.admission_key = a.admission_key

GROUP BY a.admission_source

ORDER BY early_readmission_percentage DESC;

-- Findings - Emergency Room was the most common admission source, accounting for 57,494 encounters and 6,720 early readmissions. 
-- Transfer from a Skilled Nursing Facility recorded an early readmission rate of 11.81%, 
-- slightly higher than Emergency Room at 11.69%. Some smaller admission-source categories 
-- showed higher percentages but had very limited encounter counts.


-- =====================================================
-- Q4.3: Early Readmission by Discharge Disposition
-- How does the 30-day readmission rate vary across
-- different discharge destinations?
-- =====================================================

SELECT
    a.discharge_disposition,
    COUNT(*) AS total_encounters,
    COUNT_IF(f.readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(f.readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_ADMISSION a
    ON f.admission_key = a.admission_key

GROUP BY a.discharge_disposition

ORDER BY early_readmission_percentage DESC;

-- Findings - Discharge disposition showed notable variation in early readmission rates. 
-- Encounters involving transfers to rehabilitation facilities recorded a 27.70% early readmission rate, 
-- followed by transfers to other inpatient care institutions at 20.86%. 
-- Discharges to home recorded a lower rate of 9.30%. 
-- These patterns suggest that discharge destination may be an important factor to investigate when assessing readmission risk.


-- =====================================================
-- 5. MEDICATION & TREATMENT ANALYSIS
-- =====================================================


-- =====================================================
-- Q5.1: Early Readmission by Medication Change Status
-- Do encounters with medication changes have higher
-- 30-day readmission rates?
-- =====================================================

SELECT
    med_change,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY med_change

ORDER BY early_readmission_percentage DESC;

-- Findings - Encounters involving medication changes recorded an early readmission rate of 11.82%,
-- compared with 10.59% for encounters without medication changes. 
-- This represents a difference of 1.23 percentage points. 
-- Medication changes may be a useful factor to investigate further when studying readmission patterns


-- =====================================================
-- Q5.2: Early Readmission by Diabetes Medication Status
-- Do encounters involving diabetes medication have
-- different 30-day readmission rates?
-- =====================================================

SELECT
    diabetes_med,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY diabetes_med

ORDER BY early_readmission_percentage DESC;


-- Findings - Encounters involving diabetes medication recorded an early readmission rate of 11.63%,
-- compared with 9.60% for encounters without diabetes medication. 
-- This difference of 2.03 percentage points suggests that medication status may be a useful variable for further investigation.
-- However, differences in patient characteristics and clinical needs may also influence these outcomes.


-- =====================================================
-- Q5.3: Early Readmission by Medication Change and Diabetes Medication Status
-- How do readmission rates vary when both medication
-- factors are considered together?
-- =====================================================


SELECT
    diabetes_med,
    med_change,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY
    diabetes_med,
    med_change

ORDER BY
    diabetes_med DESC,
    early_readmission_percentage DESC;

-- Findings:
-- 1. The highest early readmission rate (11.82%) was observed
--    in encounters where diabetes medication was used and a
--    medication change was recorded.
-- 2. Among encounters with diabetes medication, the early
--    readmission rate was 0.49 percentage points higher when
--    a medication change was recorded.
-- 3. Encounters without diabetes medication and without a
--    medication change had the lowest rate (9.60%).
-- 4. Only three medication combinations were present in
--    the dataset; FALSE + Ch was not observed.

-- Validation: Check available medication combinations

SELECT
    diabetes_med,
    med_change,
    COUNT(*) AS total_encounters

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY diabetes_med, med_change

ORDER BY diabetes_med DESC, med_change;    



-- =====================================================
-- Q5.4: Early Readmission by Insulin Status
-- How do 30-day readmission rates differ across
-- insulin treatment groups?
-- =====================================================

SELECT
    insulin,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER

GROUP BY insulin

ORDER BY early_readmission_percentage DESC;

-- Findings - Encounters involving insulin dosage changes recorded higher early
-- readmission rates than encounters with steady insulin treatment or no insulin.
-- The highest rate was observed among encounters where insulin dosage was decreased (13.90%), 
-- followed by increased dosage (12.99%). 
-- This suggests that insulin treatment status may be a useful factor for further readmission analysis.



-- =====================================================
-- 6. DIAGNOSIS ANALYSIS
-- =====================================================


-- =====================================================
-- Q6.1: Early Readmission by Primary Diagnosis
-- Which primary diagnosis codes are most common, and
-- what are their 30-day readmission rates?
-- =====================================================

SELECT
    diagnosis_code,
    COUNT(*) AS total_encounters,
    COUNT_IF(readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d
    ON f.diagnosis_key_1 = d.diagnosis_key

GROUP BY diagnosis_code

ORDER BY total_encounters DESC

LIMIT 15;

-- Findings - Among the 15 most frequently recorded primary diagnosis codes, 
-- code 434 recorded the highest early readmission rate at 16.22%, 
-- while code 428 contributed the largest number of early readmissions (968). 
-- These differences suggest that primary diagnosis may be a useful factor for further investigation of readmission patterns.


-- =====================================================
-- Q6.2: Primary Diagnosis Codes with Higher Readmission Rates
-- Which primary diagnosis codes have the highest rates
-- among groups with at least 500 encounters?
-- =====================================================


SELECT
    d.diagnosis_code,
    COUNT(*) AS total_encounters,
    COUNT_IF(f.readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(f.readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d
    ON f.diagnosis_key_1 = d.diagnosis_key

GROUP BY d.diagnosis_code

HAVING COUNT(*) >= 500

ORDER BY early_readmission_percentage DESC

LIMIT 15;

-- Findings - Among primary diagnosis codes with at least 500 encounters, 
-- codes 250.7 and 250.6 recorded the highest early readmission rates at 18.94% and 18.51%, respectively.
-- Code 434 also showed a relatively high rate of 16.22%. 
-- Code 428 contributed the largest number of early readmissions, with 968 encounters.


-- =====================================================
-- Q6.3: Early Readmission by Secondary Diagnosis
-- Which secondary diagnosis codes are most common, and
-- what are their 30-day readmission rates?
-- =====================================================

SELECT
    d.diagnosis_code,
    COUNT(*) AS total_encounters,
    COUNT_IF(f.readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(f.readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d
    ON f.diagnosis_key_2 = d.diagnosis_key

GROUP BY d.diagnosis_code

ORDER BY total_encounters DESC

LIMIT 15;

-- Key Findings:
-- 1. Secondary diagnosis code 403 recorded the highest early readmission rate (15.20%).
-- 2. Codes 585 and 707 followed with rates of 14.54% and 14.26%.
-- 3. Code 276 had the highest encounter volume (6,752).
-- 4. Code 428 contributed the highest number of early readmissions (842).
-- 5. These are observational associations, not evidence of causation.


-- =====================================================
-- Q6.4: Secondary Diagnosis Codes with Higher Readmission Rates
-- Which secondary diagnosis codes have the highest rates
-- among groups with at least 500 encounters?
-- =====================================================

SELECT
    d.diagnosis_code,
    COUNT(*) AS total_encounters,
    COUNT_IF(f.readmitted = '<30') AS early_readmissions,
    ROUND(
        COUNT_IF(f.readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d
    ON f.diagnosis_key_2 = d.diagnosis_key

GROUP BY d.diagnosis_code

HAVING COUNT(*) >= 500

ORDER BY early_readmission_percentage DESC

LIMIT 15;

-- Key Findings:
-- 1. Secondary diagnosis code 250.6 recorded the highest early readmission rate (16.20%).
-- 2. Code 403 followed with a rate of 15.20%.
-- 3. Code 428 contributed the highest number of early readmissions (842).
-- 4. Code 276 had the highest encounter volume (6,752).
-- 5. These findings show associations, not causation.


-- =====================================================
-- Q6.5: Early Readmission by Additional Diagnosis
-- Which additional diagnosis codes are most common, and
-- what are their 30-day readmission rates?
-- =====================================================

SELECT
    d.diagnosis_code,
    COUNT(*) AS total_encounters,
    COUNT_IF(f.readmitted = '<30') AS early_readmissions,                                                                 
    ROUND(
        COUNT_IF(f.readmitted = '<30') * 100.0 / COUNT(*),
        2
    ) AS early_readmission_percentage

FROM HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.FACT_ENCOUNTER f

LEFT JOIN HEALTHCARE_ANALYTICS.BUSINESS_ANALYTICS.DIM_DIAGNOSIS d
    ON f.diagnosis_key_3 = d.diagnosis_key

GROUP BY d.diagnosis_code

ORDER BY total_encounters DESC

LIMIT 15;


-- Key Findings:
-- 1. Additional diagnosis code 585 recorded the highest early readmission rate (16.87%).
-- 2. Code 403 followed with a rate of 16.33%.
-- 3. Code 276 had the highest encounter volume (5,175).
-- 4. Code 276 also contributed the highest number of early readmissions (603).
-- 5. These findings are observational and do not establish causation.



