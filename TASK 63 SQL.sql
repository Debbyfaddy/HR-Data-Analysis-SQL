CREATE TABLE hr (id Text ,	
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

SELECT * FROM hr

-- Data Cleaning

-- Change id column to emp_id
ALTER TABLE hr
RENAME COLUMN id TO emp_id 

-- Change data type
ALTER TABLE hr
ALTER COLUMN emp_id TYPE VARCHAR(20);

-- I want to change the birthdate date format from text to date
SELECT * FROM hr
UPDATE hr
SET birthdate =
CASE
    WHEN birthdate LIKE '%/%'
    THEN TO_CHAR(TO_DATE(birthdate, 'MM/DD/YYYY'), 'YYYY-MM-DD')
    ELSE NULL
END;

SELECT birthdate FROM hr

-- To change the data_type of the birthdate to date
ALTER TABLE hr
ALTER COLUMN birthdate TYPE DATE
USING birthdate::DATE;

-- Using the same format for hire_date, i want to change my hire_date column from text to date format

UPDATE hr
SET hire_date =
CASE
    WHEN hire_date LIKE '%/%'
    THEN TO_CHAR(TO_DATE(hire_date, 'MM/DD/YYYY'), 'YYYY-MM-DD')
    ELSE NULL
END;

-- To change the data_type of the hire_date column to date
ALTER TABLE hr
ALTER COLUMN hire_date TYPE DATE
USING hire_date::DATE;

-- To change the data type of the termdate column to date format
ALTER TABLE hr
ALTER COLUMN termdate TYPE DATE
USING termdate::DATE;



-- I want to add Age Column to my datasets
ALTER TABLE hr
ADD COLUMN age INT;

SELECT * FROM hr
-- Calculate age from birthdate
UPDATE hr
SET age = EXTRACT(YEAR FROM age(birthdate));

SELECT * FROM hr

-- I want to look for the min age and max age
SELECT
min(age) AS Youngest,
max(age) AS Oldest
FROM hr;

MIN 23- MAX 60
SELECT * FROM hr

-- Potential Questions/Analysis
/* What is the gender breakdown of employees in the company*/
SELECT gender, COUNT(*) AS COUNT
FROM hr
GROUP BY gender
ORDER BY COUNT DESC;

/* What is the race/ethnicity breakdown of employees in the company?
SELECT
COALESCE(race, 'Unknown') AS race,  -- replace NULLs with 'Unknown'
COUNT(*) AS COUNT
FROM hr
GROUP BY COALESCE(race, 'Unknown')
ORDER BY COUNT DESC;

/* What is the age distribution of employees in the company*/
-- I want to look for the min age and max age
SELECT
min(age) AS Youngest,
max(age) AS Oldest
FROM hr;

-- I want the age distribution by age group, I can group ages into ranges using CASE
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

-- /* HOW MANY EMPLOYEES WORK AT HEADQUARTERS VERSUS REMOTE LOCATION*/
SELECT 
    location,
    COUNT(*) AS total_employees
FROM hr
GROUP BY location;

/* What is the Average length of employment for employees who have been terminated*/
SELECT
    ROUND(
        AVG(
            (termdate::DATE - hire_date::DATE) / 365.0
        ), 2
    ) AS avg_years_employed
FROM hr
WHERE termdate IS NOT NULL;

-- Explanation

termdate::DATE and hire_date::DATE → cast the text columns to DATE type.
/ 365.0 → converts days into years.
ROUND(..., 2) → rounds to 2 decimal places.
WHERE termdate IS NOT NULL → only includes terminated employees.

/* How does the gender distribution vary across departments*/

SELECT
    department,
    gender,
    COUNT(*) AS COUNT
FROM hr
GROUP BY department, gender
ORDER BY department, gender; 

SELECT * FROM hr


/* What is the distribution of jobtitles across the company*/

SELECT
jobtitle,
COUNT(*) AS COUNT
FROM hr
GROUP BY jobtitle
ORDER BY COUNT DESC;

/* Which department has the highest turn_over*/
-- To find which department has the highest turnover rate, 
you need to calculate the percentage of employees who have left in each department. 
In PostgreSQL, that’s done using termdate IS NOT NULL to identify employees who have left.

SELECT
department,                                                              -- 1. The department name
COUNT(*) AS total_employees,                                             -- 2. Total employees in that dept
SUM(CASE WHEN termdate IS NOT NULL THEN 1 ELSE 0 END) AS employees_left, -- 3. Number of employees who left
ROUND(
100.0 * SUM(CASE WHEN termdate IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*),
2
) AS turnover_rate_pct                                                    -- 4. Turnover % for that dept
FROM hr
GROUP BY department                                                       -- 5. Group data by department
ORDER BY turnover_rate_pct DESC                                    -- 6. Sort from highest to lowest turnover
LIMIT 1;                                               -- 7. Show only the department with highest turnover




/* What is the distribution of employees across location by state*/
SELECT
location_state,
COUNT(*) AS total_employees
FROM hr
GROUP BY location_state
ORDER BY total_employees DESC;


/* How has the company's employee count changed over time based on hire and term dates*/

SELECT
    year,
    SUM(hired) AS total_hired,
    SUM(terminated) AS total_terminated,
    SUM(hired) - SUM(terminated) AS net_change
FROM (
    -- Hires per year
    SELECT EXTRACT(YEAR FROM hire_date::DATE)::INT AS year, COUNT(*) AS hired, 0 AS terminated
    FROM hr
    GROUP BY year

    UNION ALL

    -- Terminations per year
    SELECT EXTRACT(YEAR FROM termdate::DATE)::INT AS year, 0 AS hired, COUNT(*) AS terminated
    FROM hr
    WHERE termdate IS NOT NULL
    GROUP BY year
) AS yearly
GROUP BY year
ORDER BY year;


















				 