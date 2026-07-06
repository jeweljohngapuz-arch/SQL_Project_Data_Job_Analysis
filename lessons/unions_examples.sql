SELECT
    job_title_short,
    company_id,
    job_location

FROM
    january_jobs

-- UNION 
UNION ALL

SELECT
    job_title_short,
    company_id,
    job_location

FROM
    february_jobs

-- UNION 
UNION ALL

SELECT
    job_title_short,
    company_id,
    job_location

FROM
    march_jobs;

/*
UNION VS UNION ALL

UNION - filtered. slower. removes duplicates
UNION ALL - unfiltered. faster. keeps everything

** IMPORTANT **
in real workflow, use UNION ALL because almost always your
your're usually combining distict populations like 'with salary'
and 'without salary' where duplicates cant't logically exist.

E.G., in chef context.
1. receipt pile 1, with allergy and notes/preference attached.
2. receipt pile 2, regular orders no notes.
Use UNION ALL to combine them together no filters to see the full picture.

*/

/*
SAMPLE #1

Find job postings from the first quarter that have a salary greater than $70K
- Combine job posting tables from the first quarter of 2023 (Jan-Mar)
- Gets job postings with an average yearly salary > $70,000
*/

-- FIRST STEP
-- create the query
SELECT *
FROM january_jobs
UNION ALL
SELECT *
FROM february_jobs
UNION ALL
SELECT *
FROM march_jobs

-- SECOND STEP
-- wrap the query to make it a subquery
-- use the alias for consistency and no error issue
SELECT *
FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) AS quater1_job_postings

-- THIRD STEP
-- personalize the columns to present
-- add where filter
-- add finishing touch of order by
SELECT
    quater1_job_postings.job_title_short,
    quater1_job_postings.job_location,
    quater1_job_postings.job_via,
    quater1_job_postings.job_posted_date::date,
    quater1_job_postings.salary_year_avg
FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) AS quater1_job_postings   
WHERE 
    quater1_job_postings.salary_year_avg > 70000 AND
    quater1_job_postings.job_title_short = 'Data Analyst'
ORDER BY
    quater1_job_postings.salary_year_avg DESC;

/*
PROBLEM #1

find and combine jobs that has with or without salary info 

*/

(
SELECT 
    job_id,
    job_title, 
    'With Salary Info' AS salary_info
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NOT NULL
    OR salary_hour_avg IS NOT NULL
)
UNION ALL
(
SELECT 
    job_id,
    job_title, 
    'Without Salary Info' AS salary_info
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NULL
    AND salary_hour_avg IS NULL
)
ORDER BY
    salary_info DESC,
    job_id;

/*
PROBLEM #2

Retrieve the job id, job title short, job location, job via, skill and skill type for each job 
posting from the first quarter (January to March). Using a subquery to combine job postings 
from the first quarter (these tables were created in the Advanced Section - Practice 
Problem 6 Video) Only include postings with an average yearly salary greater than $70,000.
*/

SELECT *
FROM skills_dim
LIMIT 5;

SELECT *
FROM skills_job_dim
LIMIT 5;

SELECT  
    quarter1.job_id,
    quarter1.job_title_short,
    quarter1.job_location,
    quarter1.job_via,
    sd.skills,
    sd.type AS skill_type
FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) AS quarter1
LEFT JOIN skills_job_dim AS sjd
    ON quarter1.job_id = sjd.job_id
LEFT JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE 
    quarter1.salary_year_avg > 70000
ORDER BY
    quarter1.job_id;

/*
PROBLEM #3

Analyze the monthly demand for skills by counting the number of job postings for each
skill in the first quarter (January to March), utilizing data from separate tables for
each month. Ensure to include skills from all job postings across these months. 
The tables for the first quarter job postings were created in Practice Problem 6.
*/

SELECT *
FROM skills_dim;
SELECT *
FROM skills_job_dim;

SELECT
    sd.skills AS skills,
    EXTRACT(MONTH FROM first_quarter.job_posted_date) AS month,
    EXTRACT(YEAR FROM first_quarter.job_posted_date) AS year,
    COUNT(first_quarter.job_id) AS job_postings_count
FROM (
    SELECT * 
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) AS first_quarter
LEFT JOIN skills_job_dim AS sjd
    ON first_quarter.job_id = sjd.job_id
LEFT JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
GROUP BY
    sd.skills, EXTRACT(MONTH FROM first_quarter.job_posted_date), EXTRACT(YEAR FROM first_quarter.job_posted_date)
ORDER BY
    COUNT(first_quarter.job_id) DESC
LIMIT 10;

