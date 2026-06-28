-- EXAMPLE OF SUBQUERY
SELECT *
FROM (
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
    LIMIT 6
) AS january_jobs;

/*
PROBLEM #1

Ask: Top 5 skills most frequently mentioned in job postings.
Show: skill ID, skill name, count of mentions.

Two-step problem:
- Step 1 (subquery): count how many job postings mention each skill → skills_job_dim
- Step 2 (outer query): look up the readable skill name → skills_dim
Subquery runs first. Outer query uses its result like a table.
*/

/*
Tables:
- skills_job_dim: one row per skill-per-job. COUNT rows here to measure demand.
- skills_dim: lookup table. Join here only to get the human-readable skill name.

Why subquery and not a direct join + GROUP BY?
Because we need LIMIT 5 to happen BEFORE the join.
If we join first and then count, we count everything then cut to 5.
If we subquery first, we cut to 5 in the prep bowl, then join only those 5 rows.
*/

-- Step 0: confirm columns before writing anything
SELECT * FROM skills_job_dim LIMIT 5;
SELECT * FROM skills_dim LIMIT 5;

-- Step 1: write the inner logic first as a standalone query
-- goal: count job postings per skill, top 5 only
-- confirm this works before wrapping it in a subquery
SELECT
    skill_id,
    COUNT(job_id) AS job_posting_count
FROM
    skills_job_dim
GROUP BY
    skill_id
ORDER BY
    job_posting_count DESC
LIMIT 5;

-- Step 2: wrap Step 1 as a subquery, join to skills_dim for the name
-- outer query only selects — no counting, no grouping needed here
-- counting is already done inside the subquery
SELECT
    sd.skill_id,
    sd.skills AS skill_name,
    ts.job_skill_count
FROM (
    SELECT
        skill_id,
        COUNT(job_id) AS job_skill_count
    FROM
        skills_job_dim
    GROUP BY
        skill_id
    ORDER BY
        job_skill_count DESC
    LIMIT 5
) AS ts
JOIN skills_dim AS sd
    ON ts.skill_id = sd.skill_id;

-- PROBLEM #2
/*
1. Determine the size category ('Small', 'Medium', or 'Large') for each company by first identifying 
the number of job postings they have. 

2. Use a subquery to calculate the total job postings per 
company. 

3.1 A company is considered 'Small' if it has less than 10 job postings,
3.2 'Medium' if the number of job postings is between 10 and 50,
3.3 'Large' if it has more than 50 job postings. 

4. Implement a subquery to aggregate job counts per company before classifying them based on size.

Hint
1. Aggregate job counts per company in the subquery. This involves grouping by company and counting job postings.

2. Use this subquery in the FROM clause of your main query.

3. In the main query, categorize companies based on the aggregated job counts from the subquery with a 
CASE statement.

4. The subquery prepares data (counts jobs per company), and the outer query classifies companies based 
on these counts.

Insight:
Tables:
- job_postings_fact: has company_id and job_id — used for counting
- company_dim: has readable company name — joined for presentation only

Why subquery:
- Need to count jobs per company BEFORE classifying size
- CASE WHEN can't reference a COUNT that hasn't been calculated yet
- Subquery counts first, outer query classifies using that result

Subquery: counts job postings per company_id
Outer query: looks up company name, applies Small/Medium/Large label
*/

-- FINDOUT WHAT IS AVAILABLE
SELECT * FROM skills_dim LIMIT 5;
-- skill_id, skills, type

SELECT * FROM company_dim LIMIT 5;
-- company_id, name, link, link_googlem thumbnail

SELECT * FROM skills_job_dim LIMIT 5;
-- job_id, skill_id

SELECT * FROM job_postings_fact LIMIT 5;
-- job_id, company_id, 

-- THE SUBQUERY
SELECT
    company_id, 
    COUNT(job_id) as job_count
FROM 
    job_postings_fact
GROUP BY
    company_id
ORDER BY
    job_count DESC;

-- MERGE SUBQUERY TO MAIN QUERY
SELECT
    jc.company_id,
    cd.name AS company_name,
    CASE
        WHEN jc.job_count < 10 THEN 'Small'
        WHEN jc.job_count BETWEEN 10 AND 50 THEN 'Medium'
        ELSE 'Large'
    END AS company_size
FROM (
    SELECT
        company_id, 
        COUNT(job_id) as job_count
    FROM 
        job_postings_fact
    GROUP BY
        company_id
    ORDER BY
        job_count DESC
) AS jc
JOIN company_dim AS cd
    ON jc.company_id = cd.company_id
ORDER BY
    company_size;

-- PROBLEM #3

/*
Your goal is to find the names of companies that have
an average salary greater than the overall average 
salary across all job postings.

You'll need to use two tables: company_dim (for company names)
and job_postings_fact (for salary data). 
The solution requires using subqueries.
*/

SELECT * FROM company_dim LIMIT 5;
-- company_id, name
SELECT * FROM job_postings_fact LIMIT 5;
-- job_id, company_id, job_title_short, job_title, 
-- job_location, job_via, job_schedule_type, 

-- 1ST BUILD - Standalone query to find the average salary for each company
SELECT
    ROUND(AVG(salary_year_avg)::numeric, 2) AS average_yearly_salary
FROM
    job_postings_fact;

-- 2ND BUILD - Standalone query to find the single overall average salary across all jobs.
SELECT
    company_id,
    AVG(salary_year_avg) AS average_salary_of_a_company
FROM job_postings_fact
GROUP BY
    company_id;

-- 3RD BUILD - put all together
SELECT
    -- these will show up for presentation
    cd.name AS company_name,
    per_company_avg.average_salary_per_company

FROM 
    company_dim AS cd

    -- to join 2 tables to retrieve company name and salary average columns
    JOIN (
            -- to retrieve the average salary per company
            SELECT
                company_id,
                ROUND(AVG(salary_year_avg)::numeric, 2) AS average_salary_per_company
            FROM job_postings_fact
            GROUP BY
                company_id
    ) AS per_company_avg ON cd.company_id = per_company_avg.company_id 

-- to compare the average per company and the overall average salary
WHERE per_company_avg.average_salary_per_company >(

    -- to retrieve the overall average salary of the companies
    SELECT
        ROUND(AVG(salary_year_avg)::numeric, 2) AS average_overall_salary
    FROM
        job_postings_fact
);
