-- date functions 
-- problem #1
/*
Find the average salary both yearly (salary_year_avg) and hourly (salary_hour_avg) for job
 postings using the job_postings_fact table that were posted after June 1, 2023. 
 Group the results by job schedule type. Order by the job_schedule_type in ascending order.
*/
SELECT
    job_schedule_type,
    AVG(salary_hour_avg) AS average_hourly_salary,
    AVG(salary_year_avg) AS average_yearly_salary
FROM 
    job_postings_fact
WHERE 
    job_posted_date::date > '2023-06-01'
GROUP BY
    job_schedule_type
ORDER BY
    job_schedule_type;

-- problem #2
/*
Count the number of job postings for each month, adjusting the job_posted_date to be in 
'America/New_York' time zone before extracting the month. Assume the 
job_posted_date is stored in UTC. Group by and order by the month.
*/
-- month result
SELECT
    EXTRACT(MONTH FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST') AS month,
    COUNT(*) AS job_posting_count
FROM
    job_postings_fact
GROUP BY
    month
ORDER BY
    month;
-- day result
SELECT
    TO_CHAR(job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST', 'day') AS days,
    --EXTRACT(DOW FROM job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST') AS days,
    COUNT(*) AS job_postings
FROM
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    days
ORDER BY
    job_postings DESC;

-- problem #3
/*
Find companies (include company name) that have posted jobs offering health insurance, 
where these postings were made in the second quarter of 2023. Use date extraction 
to filter by quarter. And order by the job postings count from highest to lowest.
*/
SELECT *
FROM company_dim
LIMIT 5;

SELECT
    COUNT(jpf.job_id) AS job_posting_count,
    cd.name AS company_name,
    EXTRACT(QUARTER FROM jpf.job_posted_date) AS quarter
FROM
    job_postings_fact AS jpf
    JOIN company_dim AS cd
        ON jpf.company_id = cd.company_id
WHERE
    jpf.job_health_insurance = TRUE
    AND EXTRACT(QUARTER FROM jpf.job_posted_date) = 2
GROUP BY
    quarter, company_name
HAVING
    COUNT(jpf.job_id) >= 1
ORDER BY 
    job_posting_count DESC;

