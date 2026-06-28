-- course sample 1
SELECT
    job_title_short,
    job_location,
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM
    job_postings_fact;

-- course sample 2
SELECT
    COUNT(job_id) AS number_of_jobs,
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    location_category
ORDER BY
    number_of_jobs DESC;

-- problem #1
/*
From the job_postings_fact table, categorize the salaries from job postings that are 
data analyst jobs, and that have yearly salary information. Put salary into 3 different categories:

If the salary_year_avg is greater than or equal to $100,000, then return ‘high salary’.
If the salary_year_avg is greater than or equal to $60,000 but less than $100,000, then return ‘Standard salary.’
If the salary_year_avg is below $60,000 return ‘Low salary’.
Also, order from the highest to the lowest salaries.
*/
SELECT
    job_id,
    job_title,
    salary_year_avg,
    CASE
        WHEN salary_year_avg >= 100000 THEN 'High Salary'
        WHEN salary_year_avg BETWEEN 60000 AND 100000 THEN 'Standard Salary'
        WHEN salary_year_avg < 60000 THEN 'Low Salary'
    END AS salary_category
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NOT NULL
    AND job_title_short = 'Data Analyst'
ORDER BY
    salary_year_avg DESC;

-- problem #2
/*
Count the number of unique companies that offer work from home (WFH) versus those requiring work to be on-site. 
Use the job_postings_fact table to count and compare the distinct companies based on their WFH policy 
(job_work_from_home).
*/
SELECT
    COUNT
    (
        DISTINCT 
        CASE
            WHEN job_work_from_home = TRUE THEN company_id
        END
    ) AS with_work_from_home,

    COUNT
    (
        DISTINCT 
        CASE
            WHEN job_work_from_home = FALSE THEN company_id
        END
    ) AS no_work_from_home
FROM
    job_postings_fact;

SELECT
    CASE
        WHEN job_work_from_home = TRUE THEN 'WITH WFH'
        ELSE 'ONSITE'
    END AS wfh_policy,
    COUNT(DISTINCT company_id) AS company_count
FROM
    job_postings_fact
GROUP BY
    wfh_policy
ORDER BY
    company_count DESC;

SELECT
    CASE
        WHEN job_location = 'Anywhere' THEN 'Remote Job'
        ELSE 'Not Remote'
    END AS wfh_policy,
    COUNT(DISTINCT company_id) AS job_count
FROM
    job_postings_fact
GROUP BY
    wfh_policy
ORDER BY 
    job_count DESC;

-- problem #3
SELECT *
FROM job_postings_fact
LIMIT 5;

SELECT
    job_id,
    salary_year_avg,
    CASE
        WHEN job_title ILIKE '%Senior%' THEN 'Senior'
        WHEN job_title ILIKE '%Manager%' OR job_title ILIKE '%Lead%' THEN 'Lead/Manager'
        WHEN job_title ILIKE '%Junior%' OR job_title ILIKE '%Entry%'  THEN 'Junior/Entry'
        ELSE 'Not Specified'
    END AS experience_level,
    CASE
        WHEN job_work_from_home = TRUE THEN 'Yes'
        ELSE 'No'
    END AS remote_option
FROM
    job_postings_fact
WHERE
    salary_year_avg IS NOT NULL
ORDER BY
    job_id;
