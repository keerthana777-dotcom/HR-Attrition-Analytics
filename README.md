# HR Analytics Dashboard

An end-to-end HR analytics project analyzing employee attrition and workforce trends, built using a pandas → MySQL → Power BI pipeline.

## Project Overview

This project analyzes employee attrition patterns across job roles, company size, overtime status, and tenure using a dataset of ~59,600 employees. The goal was to identify the key drivers of attrition and present them in an interactive Power BI dashboard for HR decision-making.

**Tools used:** Python (pandas), SQL (MySQL), Power BI

## Dataset

**Source:** [Employee Attrition Classification Dataset](https://www.kaggle.com/datasets/stealthtechnologies/employee-attrition-dataset) by stealthtechnologies (Kaggle)

- 59,598 rows × 24 columns
- No missing values or duplicate records
- Key fields: Age, Gender, Years at Company, Job Role, Monthly Income, Work-Life Balance, Job Satisfaction, Overtime, Company Size, Company Tenure, Attrition (Stayed/Left)

## Pipeline

### 1. Data Cleaning — Python (pandas, Google Colab)
- Loaded the raw CSV and inspected structure, data types, and category values
- Standardized column names (removed spaces/hyphens, e.g. `Years at Company` → `YearsatCompany`)
- Verified data quality — no missing values or duplicates required handling
- Exported a clean CSV for downstream use

### 2. Analysis — SQL (MySQL, via MySQL Workbench)
Loaded the cleaned data into a MySQL database and ran the analytical layer entirely in SQL:
- Overall attrition rate and average tenure
- Attrition rate by Job Role, ranked using `RANK() OVER()`
- Attrition rate by Overtime status
- Attrition rate by Company Size
- Attrition rate by tenure band, built with `CASE WHEN` (0-2, 3-5, 6-10, 11-20, 20+ years)

### 3. Visualization — Power BI
Connected Power BI directly to the cleaned CSV and built:
- **KPI cards:** Total Employees, Attrition Rate, Average Tenure, Average Monthly Income
- **Comparison charts:** Attrition Rate by Job Role, Company Size, Overtime, and Tenure Band
- DAX measures replicate the SQL logic (e.g. `Attrition Rate = DIVIDE([Total Attritions], [Total Employees])`)

## Key Findings

- **Overtime is the strongest attrition driver** — employees working overtime show a ~52% attrition rate vs. ~44% for those who don't.
- **Attrition drops sharply with tenure** — highest in the first 0-5 years, flattening out after 6-10 years. Newer employees are the highest flight risk.
- **Company size matters** — small companies see the highest attrition, large companies the lowest.
- **Job role has minimal impact** — attrition rates are broadly similar (44-48%) across all job functions, meaning risk is distributed rather than concentrated.

## Repository Structure

```
HR_Analytics_Dashboard/
├── data/
│   ├── raw/                        # original dataset
│   └── processed/                  # cleaned dataset
├── notebooks/
│   └── data_cleaning.ipynb         # pandas cleaning (Colab)
├── sql/
│   └── hr_analytics_mysql.sql      # MySQL schema + analysis queries
├── powerbi/
│   └── HR_Attrition_Dashboard.pbix # Power BI dashboard file
└── README.md
```

## Author

Keerthana Tummala
