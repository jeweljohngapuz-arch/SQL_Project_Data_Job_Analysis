-- For debugging:
SELECT * FROM company_dim LIMIT 5;
SELECT * FROM job_postings_fact LIMIT 5;
SELECT * FROM skills_job_dim LIMIT 5;
SELECT * FROM skills_dim LIMIT 5;

SELECT
    sd.skills,
    ROUND(AVG(salary_year_avg)::numeric, 2) AS avg_salary
FROM 
    job_postings_fact AS jpf
    JOIN 
        skills_job_dim AS sjd
            ON jpf.job_id = sjd.job_id
    JOIN 
        skills_dim AS sd
            ON sjd.skill_id = sd.skill_id
WHERE 
    jpf.job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
    AND job_work_from_home = True 
GROUP BY
    sd.skills
ORDER BY
    avg_salary DESC
LIMIT 25;