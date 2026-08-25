-- ============================================================
-- HR Analytics Dashboard — MySQL Version
-- Mirrors the SQLite analysis performed in Google Colab.
-- Dataset: Employee Attrition Classification Dataset (stealthtechnologies, Kaggle)
-- Rows: 59,598 | Columns: 24
-- ============================================================

-- ------------------------------------------------------------
-- 1. Create database and table
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS hr_analytics;
USE hr_analytics;

DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    EmployeeID               INT PRIMARY KEY,
    Age                      INT,
    Gender                   VARCHAR(10),
    YearsatCompany           INT,
    JobRole                  VARCHAR(50),
    MonthlyIncome             INT,
    WorkLifeBalance           VARCHAR(20),
    JobSatisfaction           VARCHAR(20),
    PerformanceRating         VARCHAR(20),
    NumberofPromotions        INT,
    Overtime                  VARCHAR(5),
    DistancefromHome          INT,
    EducationLevel            VARCHAR(30),
    MaritalStatus             VARCHAR(20),
    NumberofDependents        INT,
    JobLevel                  VARCHAR(20),
    CompanySize                VARCHAR(20),
    CompanyTenure               INT,
    RemoteWork                   VARCHAR(5),
    LeadershipOpportunities        VARCHAR(5),
    InnovationOpportunities          VARCHAR(5),
    CompanyReputation                  VARCHAR(20),
    EmployeeRecognition                  VARCHAR(20),
    Attrition                              VARCHAR(10)
);

CREATE INDEX idx_jobrole ON employees (JobRole);
CREATE INDEX idx_attrition ON employees (Attrition);
CREATE INDEX idx_companysize ON employees (CompanySize);
CREATE INDEX idx_overtime ON employees (Overtime);

-- ------------------------------------------------------------
-- 2. Load the cleaned CSV
-- ------------------------------------------------------------
-- Requires local_infile enabled on the server/client:
--   SET GLOBAL local_infile = 1;
-- Adjust the file path to wherever HR_Employee_Attrition_clean.csv is stored.

LOAD DATA LOCAL INFILE 'HR_Employee_Attrition_clean.csv'
INTO TABLE employees
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(EmployeeID, Age, Gender, YearsatCompany, JobRole, MonthlyIncome,
 WorkLifeBalance, JobSatisfaction, PerformanceRating, NumberofPromotions,
 Overtime, DistancefromHome, EducationLevel, MaritalStatus,
 NumberofDependents, JobLevel, CompanySize, CompanyTenure, RemoteWork,
 LeadershipOpportunities, InnovationOpportunities, CompanyReputation,
 EmployeeRecognition, Attrition);

-- Verify the load
SELECT COUNT(*) AS total_rows FROM employees;


-- ------------------------------------------------------------
-- 3. Overview — Attrition Rate and Average Tenure
-- ------------------------------------------------------------
SELECT
    COUNT(*) AS total_employees,
    SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) AS total_left,
    ROUND(SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct,
    ROUND(AVG(YearsatCompany), 2) AS avg_tenure_years
FROM employees;


-- ------------------------------------------------------------
-- 4. Attrition Rate by Job Role, ranked
-- ------------------------------------------------------------
WITH role_attrition AS (
    SELECT
        JobRole,
        COUNT(*) AS headcount,
        SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) AS total_left,
        ROUND(AVG(MonthlyIncome), 2) AS avg_income,
        ROUND(AVG(YearsatCompany), 2) AS avg_tenure
    FROM employees
    GROUP BY JobRole
)
SELECT
    JobRole,
    headcount,
    total_left,
    ROUND(total_left * 100.0 / headcount, 2) AS attrition_rate_pct,
    avg_income,
    avg_tenure,
    RANK() OVER (ORDER BY total_left / headcount DESC) AS attrition_rank
FROM role_attrition
ORDER BY attrition_rank;


-- ------------------------------------------------------------
-- 5. Attrition Rate by Overtime
-- ------------------------------------------------------------
SELECT
    Overtime,
    COUNT(*) AS headcount,
    SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) AS total_left,
    ROUND(SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM employees
GROUP BY Overtime
ORDER BY attrition_rate_pct DESC;


-- ------------------------------------------------------------
-- 6. Attrition Rate by Company Size
-- ------------------------------------------------------------
SELECT
    CompanySize,
    COUNT(*) AS headcount,
    SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) AS total_left,
    ROUND(SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM employees
GROUP BY CompanySize
ORDER BY attrition_rate_pct DESC;


-- ------------------------------------------------------------
-- 7. Attrition Rate by Tenure Band (CASE WHEN)
-- ------------------------------------------------------------
WITH tenure_bands AS (
    SELECT
        CASE
            WHEN YearsatCompany <= 2 THEN '0-2 yrs'
            WHEN YearsatCompany <= 5 THEN '3-5 yrs'
            WHEN YearsatCompany <= 10 THEN '6-10 yrs'
            WHEN YearsatCompany <= 20 THEN '11-20 yrs'
            ELSE '20+ yrs'
        END AS tenure_band,
        Attrition
    FROM employees
)
SELECT
    tenure_band,
    COUNT(*) AS headcount,
    SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) AS total_left,
    ROUND(SUM(CASE WHEN Attrition = 'Left' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_pct
FROM tenure_bands
GROUP BY tenure_band
ORDER BY
    CASE tenure_band
        WHEN '0-2 yrs' THEN 1
        WHEN '3-5 yrs' THEN 2
        WHEN '6-10 yrs' THEN 3
        WHEN '11-20 yrs' THEN 4
        ELSE 5
    END;
