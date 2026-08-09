# HR DATA ANALYSIS & SQL DOCUMENTATION

---

## Dashboard Screenshots

### 1. HR Employee Distribution Report
![HR Employee Distribution Report](Screenshot%202026-03-17%20123100.png)

---

### 2. Age & Department Demographic Analysis
![Age Group and Department Breakdown](Screenshot%202026-03-17%20123248.png)

---

## 1. Project Overview
This project involves the end-to-end analysis of a company's workforce data using SQL for data processing and Power BI for visualization. The objective was to clean a raw HR dataset, extract meaningful demographic and performance metrics, and build an interactive dashboard to identify trends in employee turnover, diversity, and geographic distribution.

---

## 2. Tools & Technologies Used
* **Database Management System:** PostgreSQL (Data Cleaning, Transformation & Analysis)
* **Data Visualization:** Power BI (Interactive Dashboard & KPI Reporting)
* **Data Source Format:** CSV File (`Human Resources (1).csv`)
* **Version Control & Hosting:** GitHub

---

## 3. Data Source & Database Setup
* **Data Source:** HR Dataset containing over 22,000 employee records.
* **Database Management System:** PostgreSQL
* **Primary Table Name:** `hr`

```sql
-- Step 1: Create initial HR table structure
CREATE TABLE hr (
    id TEXT,   
    first_name TEXT,
    last_name TEXT,
    birthdate TEXT, 
    gender TEXT,    
    race TEXT, 
    department TEXT, 
    jobtitle TEXT,  
    location TEXT,  
    hire_date TEXT, 
    termdate TIMESTAMPTZ, 
    location_city TEXT,   
    location_state TEXT
);

-- View initial table layout
SELECT * FROM hr;
4. Data Cleaning & Transformation
SQL
-- Step 2: Rename 'id' column to 'emp_id' and update data type
ALTER TABLE hr
RENAME COLUMN id TO emp_id; 

ALTER TABLE hr
ALTER COLUMN emp_id TYPE VARCHAR(20);

-- Step 3: Format and convert birthdate from TEXT to DATE
UPDATE hr
SET birthdate = CASE
    WHEN birthdate LIKE '%/%' THEN TO_CHAR(TO_DATE(birthdate, 'MM/DD/YYYY'), 'YYYY-MM-DD')
    ELSE NULL
END;

ALTER TABLE hr
ALTER COLUMN birthdate TYPE DATE
USING birthdate::DATE;

-- Step 4: Format and convert hire_date from TEXT to DATE
UPDATE hr
SET hire_date = CASE
    WHEN hire_date LIKE '%/%' THEN TO_CHAR(TO_DATE(hire_date, 'MM/DD/YYYY'), 'YYYY-MM-DD')
    ELSE NULL
END;

ALTER TABLE hr
ALTER COLUMN hire_date TYPE DATE
USING hire_date::DATE;

-- Step 5: Convert termdate to DATE format
ALTER TABLE hr
ALTER COLUMN termdate TYPE DATE
USING termdate::DATE;

-- Step 6: Add and calculate 'age' column
ALTER TABLE hr
ADD COLUMN age INT;

UPDATE hr
SET age = EXTRACT(YEAR FROM AGE(birthdate));
5. Key Analytical Queries
Demographic Analysis
SQL
-- Min and Max Age Verification
SELECT 
    MIN(age) AS Youngest,
    MAX(age) AS Oldest
FROM hr;

-- Gender Breakdown
SELECT 
    gender,
    COUNT(*) AS count
FROM hr
GROUP BY gender
ORDER BY count DESC;

-- Race & Ethnicity Breakdown
SELECT
    COALESCE(race, 'Unknown') AS race,
    COUNT(*) AS count
FROM hr
GROUP BY COALESCE(race, 'Unknown')
ORDER BY count DESC;

-- Age Distribution Groups
SELECT
    gender,
    CASE 
        WHEN DATE_PART('year', AGE(birthdate)) BETWEEN 23 AND 30 THEN '23-30'
        WHEN DATE_PART('year', AGE(birthdate)) BETWEEN 31 AND 40 THEN '31-40'
        WHEN DATE_PART('year', AGE(birthdate)) BETWEEN 41 AND 50 THEN '41-50'
        WHEN DATE_PART('year', AGE(birthdate)) BETWEEN 51 AND 60 THEN '51-60'
    END AS age_group,
    COUNT(*) AS total_employees
FROM hr
GROUP BY age_group, gender
ORDER BY age_group, gender;
Workforce Distribution & Operations
SQL
-- Work Location Breakdown (Headquarters vs. Remote)
SELECT 
    location,
    COUNT(*) AS total_employees
FROM hr
GROUP BY location;

-- Employee Distribution across Location States
SELECT
    location_state,
    COUNT(*) AS total_employees
FROM hr
GROUP BY location_state
ORDER BY total_employees DESC;

-- Gender Distribution Across Departments
SELECT
    department,
    gender,
    COUNT(*) AS count
FROM hr
GROUP BY department, gender
ORDER BY department, gender;

-- Job Title Distribution
SELECT
    jobtitle,
    COUNT(*) AS count
FROM hr
GROUP BY jobtitle
ORDER BY count DESC;
Turnover & Retention Analysis
SQL
-- Average Length of Employment for Terminated Employees
SELECT
    ROUND(
        AVG((termdate::DATE - hire_date::DATE) / 365.0), 2
    ) AS avg_years_employed
FROM hr
WHERE termdate IS NOT NULL;

-- Department with the Highest Turnover Rate
SELECT
    department,
    COUNT(*) AS total_employees,
    SUM(CASE WHEN termdate IS NOT NULL THEN 1 ELSE 0 END) AS employees_left,
    ROUND(
        100.0 * SUM(CASE WHEN termdate IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 2
    ) AS turnover_rate_pct
FROM hr
GROUP BY department
ORDER BY turnover_rate_pct DESC
LIMIT 1;

-- Net Employee Change Over Time (Yearly Hires vs Terminations)
SELECT
    year,
    SUM(hired) AS total_hired,
    SUM(terminated) AS total_terminated,
    SUM(hired) - SUM(terminated) AS net_change
FROM (
    SELECT EXTRACT(YEAR FROM hire_date::DATE)::INT AS year, COUNT(*) AS hired, 0 AS terminated
    FROM hr
    GROUP BY year

    UNION ALL

    SELECT EXTRACT(YEAR FROM termdate::DATE)::INT AS year, 0 AS hired, COUNT(*) AS terminated
    FROM hr
    WHERE termdate IS NOT NULL
    GROUP BY year
) AS yearly
GROUP BY year
ORDER BY year;
6. Key Findings & Insights
Demographics: The workforce predominantly spans age groups from 23 to 60. The majority of employees are based at headquarters (75%) compared to remote locations (25%).

Turnover & Retention: The average length of employment for terminated staff is 10 years. Departments like Auditing and Research & Development exhibit higher turnover percentages requiring targeted retention strategies.

Geographic Spread: The largest concentration of staff resides in Ohio, Pennsylvania, and Michigan.

7. Reflection & Recommendations
SQL Techniques Learned: Applied CASE statements for date cleaning, EXTRACT and AGE functions for demographic calculations, and UNION ALL for calculating yearly net changes in headcount.

Future Work: Consider normalizing the single flat table into a Star Schema with separate dimension tables (e.g., dim_employee, dim_department, dim_location) to optimize database scalability and performance.
