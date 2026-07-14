WITH skills_demand AS (
    SELECT
        skill_id,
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
        sd.skills
    ORDER BY
        skill_id
)

WITH average_salary AS (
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
)