SELECT job_posted_date
FROM job_postings_fact
LIMIT 10;

-- change timestamp format to a date format using ::DATE
SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date:: DATE AS date
FROM job_postings_fact
LIMIT 10;


-- date with time = timestamp
SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date AS date_time --
FROM job_postings_fact
LIMIT 5;


-- setting up a timezone on a table that has no timezone yet
-- from 17:46 UTC to 12:46 EST
SELECT
    job_title_short AS title,
    job_location AS location,
    job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EST' --
FROM
    job_postings_fact
LIMIT 6;

-- etract a value from a column then move to a new column
SELECT
    job_title_short AS title,
    job_location AS location,
    job_posted_date,
    EXTRACT(MONTH FROM job_posted_date) AS column_month, --
    EXTRACT(YEAR FROM job_posted_date) AS column_year
FROM
    job_postings_fact
LIMIT 7;

-- 
SELECT
    COUNT(job_id) AS job_posted_count,
    EXTRACT(MONTH FROM job_posted_date) AS month
FROM 
    job_postings_fact
WHERE
    job_title_short = 'Data Analyst'
GROUP BY
    month
ORDER BY
    job_posted_count DESC;