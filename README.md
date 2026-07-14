# SQL Project: Data Job Analysis

### Introduction

This project is my attempt to stop guessing about which skills to learn and actually look at the data. I focused on Data Analyst roles — filtering for remote positions, real salary figures, and the skills that show up repeatedly in high-paying postings.

The goal was practical: figure out where to put my time as someone building toward a data analyst career.

SQL queries for this project: [SQL_Project_Data_Job_Analysis](https://github.com/jeweljohngapuz-arch/SQL_Project_Data_Job_Analysis)

---

### Background

I built this project as part of my BI Analyst bootcamp, following Luke Barousse's SQL course using his job postings dataset. The data covers real job postings with salary information, required skills, job titles, and locations.

The dataset: [Luke Barousse's SQL Course](https://lukebarousse.com/sql)

The five questions I set out to answer:

1. What are the top-paying Data Analyst jobs?
2. What skills do those top-paying jobs require?
3. What are the most in-demand skills for Data Analysts?
4. Which skills are associated with higher salaries?
5. What are the most optimal skills to learn — high demand AND high paying?

---

### Tools I Used

- **SQL** — all analysis written in queries; the entire project lives here
- **PostgreSQL** — database management system where the job posting data was stored and queried
- **VS Code** with the SQLTools extension — my main working environment for writing and running queries
- **Git & GitHub** — version control and project hosting

---

### The Analysis

Each query targeted one specific question about the Data Analyst job market.

#### 1. Top-Paying Data Analyst Jobs

Filtered for remote Data Analyst roles with salary data available, then ranked the top 10. I added a company name JOIN so each result was actually readable — a job title without a company name isn't that useful.

```sql
SELECT
    job_id,
    job_title,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date,
    cd.name AS company_name
FROM
    job_postings_fact AS jpf
LEFT JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id
WHERE 
    job_title = 'Data Analyst'
    AND job_location = 'Anywhere'
    AND salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg DESC
LIMIT 10;
```

---

#### 2. Skills for Top-Paying Jobs

Used a CTE to isolate the top 10 paying roles first, then joined to the skills tables to see what employers were actually asking for in those postings.

```sql
WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        salary_year_avg
    FROM
        job_postings_fact AS jpf
    LEFT JOIN company_dim AS cd
        ON jpf.company_id = cd.company_id
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere' 
        AND salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 10
) 

SELECT
    tpj.*,
    sd.skills AS skills_required
FROM
    top_paying_jobs AS tpj
JOIN skills_job_dim AS sjd
    ON tpj.job_id = sjd.job_id
JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
ORDER BY
    salary_year_avg DESC;
```

**Skill frequency across the top 10 roles:**

| Skill | Jobs Requiring It |
|---|---|
| SQL | 10 / 10 |
| Python | 8 / 10 |
| Tableau | 7 / 10 |
| R | 5 / 10 |
| Snowflake | 3 / 10 |
| Pandas | 3 / 10 |
| Excel | 3 / 10 |
| Azure | 2 / 10 |
| AWS | 2 / 10 |

SQL showed up in every single top-paying role. Python and Tableau appeared together in most of the $185K–$255K range. Cloud tools like Azure, AWS, and Snowflake clustered at Director-level titles.

---

#### 3. Most In-Demand Skills

Counted how many job postings required each skill across all Data Analyst roles — not just the top 10.

```sql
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
```

| Skill | Demand Count |
|---|---|
| SQL | 7,291 |
| Excel | 4,611 |
| Python | 4,330 |
| Tableau | 3,745 |
| Power BI | 2,609 |

---

#### 4. Skills Associated with Higher Salaries

Shifted from counting demand to averaging salary — filtered to remote roles only to keep the comparison fair.

```sql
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
```

Niche tools (PySpark, Couchbase, Watson) showed the highest average salaries — but low demand. High average salary doesn't automatically mean high opportunity if only a handful of postings require it.

---

#### 5. Optimal Skills — High Demand AND High Paying

The most useful question: where do demand and salary actually intersect? Used two CTEs — one for demand count, one for average salary — then joined them on skill ID.

```sql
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
```

---

### What I Learned

- **CTEs make multi-step problems readable.** When one result needs to feed into another, breaking it into named steps is worth the extra lines — both for debugging and for anyone else reading the code.
- **Execution order matters more than write order.** WHERE runs before GROUP BY, which runs before SELECT. Using a SELECT alias inside HAVING breaks the query. Writing HAVING when you mean WHERE filters the wrong rows. Understanding the order prevented a lot of silent failures.
- **INNER JOIN vs LEFT JOIN changes your counts.** For demand analysis, LEFT JOIN lets NULL skill rows into the count and inflates the numbers. INNER JOIN keeps only rows with matching skills — which is what the question actually asks for.
- **Filter values have to match the data exactly.** `'Data Analytics'` returns zero rows. `'Data Analyst'` returns thousands. Small mismatches produce empty results with no error message — always verify column values before assuming the query is wrong.
- **Build the inner query first.** Writing and confirming the inner query before wrapping it in a CTE or subquery saved time on every problem. Errors are easier to spot in isolation.

---

### Insights

1. **Top-Paying Roles:** The highest-paying remote Data Analyst role in the dataset came in at $255,829 — an Associate Director title. Most of the top 10 were Principal or Director-level, not entry-level analyst roles.

2. **Skills Behind the Top Salaries:** SQL appeared in all 10 top-paying roles. Python and Tableau appeared together in most of the $185K+ range. This is the core stack — not optional, not advanced.

3. **Most In-Demand Skills:** SQL leads overall demand by a wide margin, followed by Excel, Python, Tableau, and Power BI. These five account for the bulk of what employers are actually asking for.

4. **Highest-Paying Skills:** Niche and specialized tools command the highest average salaries — but with low posting volume. The practical takeaway is that chasing niche tools for salary alone is a risky strategy without the foundational skills underneath.

5. **Optimal Skills:** SQL, Python, and Tableau sit at the intersection of high demand and competitive salary for remote Data Analyst roles. These are where the best return on learning time is for someone entering or growing in the field.

---

### Conclusion

The data makes a clear case for a focused approach over a broad one. SQL, Python, and Tableau cover the core of what top-paying and high-demand Data Analyst roles require. Cloud tools and specialized platforms become relevant at senior and director levels — worth building toward, but not the starting point.

For anyone targeting data analyst roles, the evidence in this dataset supports learning the core stack well before expanding into specialized tools.
