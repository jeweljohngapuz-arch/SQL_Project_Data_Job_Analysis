
-- For debugging:
SELECT * FROM company_dim LIMIT 5;
SELECT * FROM job_postings_fact LIMIT 5;
SELECT * FROM skills_job_dim LIMIT 5;
SELECT * FROM skills_dim LIMIT 5;

SELECT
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
GROUP BY
    sd.skills
ORDER BY
    demand_count DESC
LIMIT 5;

    



