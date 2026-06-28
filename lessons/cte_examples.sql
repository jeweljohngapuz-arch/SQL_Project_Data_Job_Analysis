-- EXAMPLE OF CTE
WITH january_jobs AS (
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
    LIMIT 10
)

SELECT *
FROM january_jobs;


-- EXAMPLE OF CTE
WITH company_job_count AS (
    SELECT
        company_id,
        COUNT(*) AS total_jobs
    FROM    
        job_postings_fact
    GROUP BY
        company_id
)

SELECT 
    cd.name AS company_name,
    cjc.total_jobs
FROM 
    company_dim cd
    LEFT JOIN company_job_count cjc
        ON cjc.company_id = cd.company_id
ORDER BY
    total_jobs DESC;

-- PRACTICE PROBLEM #7

** IMPORTANT
-- CTE IS A RESUABLE QUERY, USE IT AS IS AND CUSTOMIZE THE SELECT QUERY FOR PRESENTATION

/*
Find the count of the number of remote job postings per skill. 
-Display the top 5 skills by their demand in remote jobs. 
-Include skill ID, name, and count of postings requiring the skill.
*/

/*
1. It is some how a temporary table or a preset query or stand by query for exact use or to customize
2. this will only return skill_id and skill_count column
3. it aggregated the skill count, group in skill id
4. it uses inner join to filter only with matching values
5. main goal is to count only skills that has work from home
6. joins two table to work together because they need each of the content for the ask
*/
WITH remote_job_skills AS (
    SELECT 
        skill_id,
        COUNT(*) AS skill_count
    FROM
        skills_job_dim AS sjd
        INNER JOIN job_postings_fact AS jpf
            ON sjd.job_id = jpf.job_id
    WHERE
        jpf.job_work_from_home = TRUE
    GROUP BY
        skill_id
)

/*
1. the CTE or temporary table join with the skills dim table
2. this query is how the temp table will be presented after customizing it
3. returns skill id, skill name skills dim table and skill count from remote job skills CTE table
4. the skill count doesnt need to be in group bec its done in CTE
5. 
*/
SELECT 
    sd.skill_id,
    skills AS skill_name,
    skill_count
FROM 
    remote_job_skills AS rjs
    INNER JOIN 
        skills_dim AS sd
            ON sd.skill_id = rjs.skill_id
ORDER BY
    skill_count DESC
LIMIT 5;


/*
PROBLEM #1
Identify companies with the most diverse (unique) job titles. Use a CTE 
to count the number of unique job titles per company, then select companies 
with the highest diversity in job titles.

WHAT TO DO:
What does the CTE need to produce? (What columns, from what table?)
1. count company names with diverse job titles
What does the outer query do with that CTE result?
2. select companies with highest diversity top 10
*/

-- STEP 1 - SEE THE COLUMNS AVAILABLE
SELECT * FROM job_postings_fact LIMIT 5;

-- STEP 2 BUILD THE CTE - the kitchen
-- CTE WRAPPER using WITH temp column AS ()
-- company_title_diversity is a preset query to count unique job titles in each company
WITH company_title_diversity AS  (
    -- retrieve company id and count unique titles using distinct in job title column
    SELECT
        company_id,
        COUNT(DISTINCT job_title) AS distinct_title_count
    FROM
        job_postings_fact
    GROUP BY 
        company_id
)

-- STEP 3 USE THE CTE AND PRESENT USING ANOTHER FINAL QUERY - the dining room 
-- retrieve and present company name and unique job title count
SELECT
    cd.name AS company_name,
    ctd.distinct_title_count

-- inner joins 2 tables to show filtered values no null
-- anchor table is the CTE with a true table join using company_id    
FROM 
    company_title_diversity AS ctd
    JOIN company_dim AS cd
        ON ctd.company_id = cd.company_id
-- ordered by highest to lowest and limit to top 10 only
ORDER BY
    distinct_title_count DESC
LIMIT 10;

/*
PROBLEM #2
Explore job postings by listing job id, job titles, company names, and their
average salary rates, while categorizing these salaries relative to the average
 in their respective countries. Include the month of the job posted date. 
 Use CTEs, conditional logic, and date functions, to compare individual 
 salaries with national averages.

What does the CTE produce? (One row = what?)
 to calculate the average salary for each country.
How many JOINs does the outer query need, and what's connecting them?
FROM job_postings_fact and join company_dim
*/

SELECT * FROM job_postings_fact LIMIT 5;
SELECT * FROM  company_dim  LIMIT 5;

WITH country_average_salary AS (
    SELECT
        job_country,
        ROUND(AVG(salary_year_avg)::numeric, 2) AS average_salary_per_company
    FROM
        job_postings_fact
    GROUP BY
        job_country
)

SELECT 
    jpf.job_id,
    jpf.job_title,
    cd.name AS company_name,
    cas.average_salary_per_company,
    CASE 
        WHEN jpf.salary_year_avg > cas.average_salary_per_company THEN 'Above Average'
        ELSE 'Below Average'
    END AS salary_rating,
    EXTRACT(MONTH FROM job_posted_date) AS month_job_posted
FROM
    country_average_salary AS cas
    JOIN job_postings_fact AS jpf
        ON cas.job_country = jpf.job_country
    JOIN company_dim AS cd
        ON jpf.company_id = cd.company_id
    ORDER BY
        month_job_posted DESC;
    

