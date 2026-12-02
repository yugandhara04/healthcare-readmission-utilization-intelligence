# Healthcare Readmission & Utilization Intelligence

An end-to-end healthcare analytics project exploring hospital readmissions, patient utilization patterns, admission characteristics, and treatment-related factors using Python, Snowflake SQL, and Power BI.

## 1. Project Overview

Hospital readmissions are an important indicator of healthcare quality and operational performance. Understanding patterns associated with readmission can help healthcare organizations identify areas that may require closer attention.

This project analyzes hospital encounter data to explore early readmissions, patient utilization, admission and discharge patterns, and treatment-related characteristics.

The project follows an end-to-end analytics workflow, from data assessment and preparation in Python to dimensional modeling and business analysis in Snowflake, followed by interactive dashboard development in Power BI.

## 2. Business Objectives

The analysis focuses on the following business questions:

- What proportion of hospital encounters results in early readmission?
- How do readmission patterns vary across age groups and demographic categories?
- Is previous hospital utilization associated with higher readmission rates?
- How do admission types and discharge dispositions relate to readmission?
- What patterns can be observed across medication changes and diabetes treatment?
- Which diagnosis groups have higher early readmission rates?

## 3. Tools & Technologies

| Tool | Purpose |
|---|---|
| Python | Data assessment and preparation |
| Pandas | Data cleaning and manipulation |
| NumPy | Data processing |
| Snowflake | Data loading, SQL analysis, and dimensional modeling |
| SQL | Business analysis and data validation |
| Power BI | Interactive dashboards and reporting |
| DAX | Measures and analytical calculations |
| GitHub | Project documentation and version sharing |

## 4. Dataset

**Source:** UCI Machine Learning Repository

**Dataset:** Diabetes 130-US Hospitals for Years 1999–2008

[Access the dataset](https://archive.ics.uci.edu/dataset/296/diabetes+130-us-hospitals-for-years-1999-2008)

**DOI:** https://doi.org/10.24432/C5230J

**License:** CC BY 4.0

### Dataset Overview

- 101,766 hospital encounter records
- 50 original attributes
- 71,518 unique patients
- One row represents one hospital encounter.
- Readmission outcomes are categorized as `<30`, `>30`, and `NO`.

The dataset contains information about patient demographics, admission details, diagnoses, hospital utilization, medications, and readmission outcomes.

## 5. Project Workflow

### Phase 1: Data Assessment & Preparation — Python

The initial dataset assessment and cleaning were performed using Python, Pandas, and NumPy.

Key activities:

- Examined dataset structure, dimensions, and data types.
- Checked missing values and inconsistent placeholders.
- Investigated duplicate records and identifier uniqueness.
- Reviewed categorical distributions and unique values.
- Prepared the dataset for analytical use.

**Data cleaning decisions:**

| Column(s) | Treatment |
|---|---|
| `medical_specialty`, `payer_code` | Missing values replaced with `Unknown` |
| `race` | Missing values replaced with `Unknown` |
| `diag_1`, `diag_2`, `diag_3` | Missing diagnosis values replaced with `Unknown` |
| `max_glu_serum`, `A1Cresult` | Missing values replaced with `Not Recorded` |
| `gender` | Three `Unknown/Invalid` entries converted to `Unknown` |

These decisions preserve missing-information categories rather than assuming that unavailable information represents a particular clinical value.

### Phase 2: Snowflake Data Loading & Modeling

The cleaned dataset was loaded into Snowflake for structured analysis.

**Database:** `HEALTHCARE_ANALYTICS`

**Schemas:**
- `SOURCE_DATA`
- `BUSINESS_ANALYTICS`

**Data loading results:**
- 101,766 records loaded into `SOURCE_DATA.DIABETIC_CLEANED`.
- Zero load errors reported.

**Dimensional modeling:**

A dimensional model was created to support analytical queries.

| Table | Description |
|---|---|
| `FACT_ENCOUNTER` | Central fact table containing hospital encounter-level records |
| `DIM_ADMISSION` | Admission-related descriptive attributes |
| `DIM_DIAGNOSIS` | Diagnosis codes used for diagnosis analysis |

**Model validation:**
- 101,766 records in the encounter fact table.
- 101,766 unique encounter IDs.
- 71,518 unique patients.
- No duplicate encounter IDs.
- No null dimension keys in the validated model.

The diagnosis dimension is used in multiple roles to analyze primary, secondary, and additional diagnosis positions.

### Phase 3: SQL Business Analysis

SQL analysis was performed in Snowflake using 15 business-focused queries across six analytical areas.

**Analytical areas:**

1. Readmission overview
2. Demographic analysis
3. Patient utilization and previous hospital visits
4. Admission and discharge analysis
5. Medication and treatment analysis
6. Diagnosis-based readmission analysis

**SQL concepts applied:**

- Aggregate functions and conditional aggregation (`COUNT`, `COUNT_IF`, `SUM`)
- Joins (`LEFT JOIN`)
- Grouping and filtering (`GROUP BY`, `HAVING`)
- Window functions (`SUM() OVER()`)
- Sorting and limiting results (`ORDER BY`, `LIMIT`)
- Percentage calculations and comparative analysis

**SQL files:**

- [Database Setup](snowflake/sql/01_database_setup.sql)
- [Data Loading](snowflake/sql/02_load_data.sql)
- [Data Modeling](snowflake/sql/03_data_modeling.sql)
- [Analysis Queries](snowflake/sql/04_analysis_queries.sql)

### Phase 4: Power BI Dashboard

An interactive Power BI dashboard was developed to communicate the analysis through KPIs, visual comparisons, and slicers.

The dashboard contains three analytical pages.

#### Page 1 — Readmission Overview

Focuses on the overall readmission distribution and demographic patterns.

Key elements:
- Total encounters
- Early readmission rate
- Readmission category distribution
- Age-group analysis
- Gender and race distribution

![Readmission Overview](screenshots/01_Readmission_Overview.png)

#### Page 2 — Healthcare Utilization & Operations

Explores previous healthcare utilization and operational characteristics.

Key elements:
- Average length of hospital stay
- Previous inpatient and emergency visits
- Admission type and source
- Discharge disposition
- Utilization patterns

![Healthcare Utilization](screenshots/02_Healthcare_Utilization.png)

#### Page 3 — Clinical & Treatment Analysis

Examines treatment-related characteristics and diagnosis patterns.

Key elements:
- Medication changes
- Diabetes medication usage
- Insulin treatment patterns
- Average number of medications
- Diagnosis volume and early readmission rates

![Clinical and Treatment Analysis](screenshots/03_Clinical_Treatment_Analysis.png)

#### Data Model

The Power BI model uses a fact-and-dimension structure with relationships supporting encounter, admission, and diagnosis analysis.

![Power BI Data Model](screenshots/04_PowerBI_Data_Model.png)

## 6. Key Findings

### Overall Readmission

- Total hospital encounters: 101,766.
- Early readmissions (`<30`): 11,357.
- Early readmission rate: 11.16%.
- Readmissions after 30 days (`>30`): 35,545.
- Encounters with no recorded readmission (`NO`): 54,864.

The 11.16% figure represents the proportion of encounters classified as early readmissions, not the percentage of unique patients readmitted.

### Age-Group Patterns

- The `[70-80)` age group had the highest encounter volume, with 26,068 encounters.
- The `[20-30)` age group had the highest early readmission rate at 14.24%, based on 1,657 encounters.
- The `[80-90)` age group had an early readmission rate of 12.08%.

The highest rate and highest encounter volume occur in different age groups.

### Previous Hospital Utilization

Early readmission rates increased from 8.44% among encounters with zero previous inpatient visits to 23.61% among encounters with four previous inpatient visits.

This indicates an association between previous inpatient utilization and early readmission.

### Admission & Discharge Patterns

- Emergency admissions had an early readmission rate of 11.52%.
- Urgent admissions had a rate of 11.18%.
- Elective admissions had a rate of 10.39%.
- Encounters discharged to rehabilitation facilities showed a higher early readmission rate than encounters discharged home.

These patterns highlight areas that may warrant further investigation, particularly discharge coordination and post-hospital care.

### Medication & Treatment Patterns

- Encounters with a medication change had an early readmission rate of 11.82%, compared with 10.59% for encounters without a medication change.
- Encounters with diabetes medication recorded had a rate of 11.63%, compared with 9.60% where diabetes medication was not recorded.
- Insulin treatment categories also showed differences in early readmission rates.

These are observed associations and should not be interpreted as evidence that medication changes or treatments cause readmission.

## 7. Business Recommendations

Based on the observed patterns, the following areas could be considered for further operational review:

- **High-utilization patients:** Review encounters involving repeated previous inpatient visits and assess opportunities for improved follow-up.
- **Discharge coordination:** Examine discharge planning and post-discharge support for patients transferred to rehabilitation and other inpatient care settings.
- **Medication management:** Review medication reconciliation and follow-up processes after discharge.
- **Age-group monitoring:** Monitor higher-volume age groups while considering both encounter volume and readmission rate.
- **Diagnosis-based investigation:** Further investigate diagnosis groups with higher early readmission rates using validated diagnosis descriptions.

## 8. Important Metric Definitions

| Metric | Definition |
|---|---|
| Total Encounters | Count of hospital encounters |
| Early Readmission Rate | Encounters with `readmitted = '<30'` divided by total encounters |
| Readmission After 30 Days | Encounters with `readmitted = '>30'` |
| No Recorded Readmission | Encounters with `readmitted = 'NO'` |
| Average Length of Stay | Average number of days spent in the hospital |

**Important:** Readmission rates in this project are calculated at the encounter level. They should not be interpreted as patient-level readmission probabilities.

## 9. Repository Structure

```text
healthcare-readmission-utilization-intelligence/
│
├── notebooks/
│   └── 01_initial_data_assessment.ipynb
│
├── documentation/
│   └── Business_Insights.md
│
├── snowflake/
│   └── sql/
│       ├── 01_database_setup.sql
│       ├── 02_load_data.sql
│       ├── 03_data_modeling.sql
│       └── 04_analysis_queries.sql
│
├── powerbi/
│   └── Healthcare_Readmission_Utilization_Intelligence.pbix
│
├── screenshots/
│   ├── 01_Readmission_Overview.png
│   ├── 02_Healthcare_Utilization.png
│   ├── 03_Clinical_Treatment_Analysis.png
│   └── 04_PowerBI_Data_Model.png
│
├── .gitignore
└── README.md
```

**Note:** The raw and processed CSV files and Python virtual environment are kept locally and are not included in this repository.

## 10. How to Reproduce the Project

1. Download the original dataset from the UCI Machine Learning Repository.
2. Place the downloaded source files in the local `data/raw/` directory.
3. Set up a Python environment and install the required packages (`pandas` and `numpy`).
4. Open and execute `notebooks/01_initial_data_assessment.ipynb` to inspect and prepare the dataset.
5. Export the cleaned dataset to the local `data/processed/` directory.
6. Set up the Snowflake database and schemas using the SQL scripts.
7. Load the cleaned dataset into Snowflake and execute the data modeling and analysis scripts.
8. Connect Power BI to the Snowflake tables and open the dashboard project.

SQL scripts were developed and executed in Snowflake. A Snowflake account and access to the prepared dataset are required to reproduce the SQL workflow.

## 11. Limitations & Considerations

- The dataset covers hospital encounters from 1999 to 2008 and may not reflect current healthcare practices.
- The dataset does not provide exact encounter dates suitable for chronological trend analysis.
- Age is provided in grouped categories rather than exact values.
- Missing values and unknown categories may affect some comparisons.
- Some demographic and diagnosis categories have relatively small encounter counts.
- Diagnosis codes should be validated against the relevant ICD-9-CM descriptions before drawing clinical conclusions.
- The analysis identifies associations and patterns, not causal relationships.
- The readmission metric is encounter-based rather than patient-based.

## 12. Conclusion

This project demonstrates an end-to-end healthcare analytics workflow using Python, Snowflake SQL, and Power BI.

It combines data preparation, dimensional modeling, SQL-based business analysis, and interactive dashboard development to explore hospital readmission and utilization patterns.

The findings provide a starting point for further investigation into patient utilization, discharge processes, and treatment-related patterns while highlighting the importance of data quality, appropriate metric definitions, and responsible interpretation.

---

**Dataset attribution:** Diabetes 130-US Hospitals for Years 1999–2008, UCI Machine Learning Repository. Licensed under CC BY 4.0.