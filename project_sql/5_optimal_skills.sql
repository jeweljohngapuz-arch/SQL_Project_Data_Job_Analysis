SELECT * FROM company_dim LIMIT 5;
SELECT * FROM job_postings_fact LIMIT 5;
SELECT * FROM skills_job_dim LIMIT 5;
SELECT * FROM skills_dim LIMIT 5;

WITH skills_demand AS (
    SELECT
        sd.skill_id,
        sd.skills,
        COUNT(jpf.job_id) AS demand_count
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
        sd.skill_id
),

average_salary AS (
    SELECT
        sd.skill_id,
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
        sd.skill_id
)

SELECT
    main_sd.skills,
    main_sd.demand_count,
    main_as.avg_salary
FROM 
    skills_demand AS main_sd
JOIN 
    average_salary AS main_as
        ON main_sd.skill_id = main_as.skill_id
ORDER BY
    demand_count DESC,
    avg_salary DESC
LIMIT 10;