# SQL Project: Data Job Analysis

## Introduction

This project came out of a simple question: if I'm going to spend time learning tools as a data analyst, which ones actually matter for landing a well-paying job?

Instead of guessing, I wrote SQL queries against a real dataset of job postings to find out. The result is five analyses that answer the most practical questions any analyst job-seeker should be asking.

---

## Background

The dataset used is `job_postings_fact` — a collection of real job postings with salary data, required skills, job titles, and location. I filtered specifically for Data Analyst roles throughout this project.

The five questions I set out to answer:

1. What are the top-paying jobs for my role?
2. What skills do those top-paying roles require?
3. What are the most in-demand skills overall?
4. What skills command the highest average salary?
5. What skills are both high-demand AND high-paying — the optimal ones to learn?

---

## Tools I Used

- **PostgreSQL** — all queries written and tested here
- **VS Code** with the SQLTools extension — my main working environment
- **Git & GitHub** — version control and project hosting

---

## The Analysis

### 1. Top-Paying Data Analyst Jobs

Filtered for remote roles with salary data available, then ranked the top 10 by average yearly salary.

```sql
WITH top_paying_jobs AS (
    SELECT
        job_id,
        job_title,
        salary_year_avg
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND job_location = 'Anywhere'
        AND salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 10
)

SELECT
    tpj.job_id,
    tpj.job_title,
    tpj.salary_year_avg,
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

Top salaries ranged from $184,000 to $255,829. Director and Principal-level titles dominated the top 10.

---

### 2. Skills Behind the Top-Paying Roles

By joining the top 10 jobs to the skills tables, the skill requirements behind those salaries became clear.

**Key finding:** SQL appeared in all 10 roles. Python appeared in 8. Tableau in 7. Cloud tools like Azure, AWS, and Snowflake clustered at the Director level ($189K+).

---

### 3. Most In-Demand Skills

Counted how many job postings required each skill, filtered to Data Analyst roles only.

```sql
SELECT
    sd.skills,
    COUNT(jpf.job_id) AS demand_count
FROM
    job_postings_fact AS jpf
JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
JOIN skills_dim AS sd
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
| SQL | highest |
| Excel | 2nd |
| Python | 3rd |
| Tableau | 4th |
| Power BI | 5th |

---

### 4. Top Skills by Average Salary

Shifted from counting demand to averaging salary — which skills actually pay more when they appear in a posting?

```sql
SELECT
    sd.skills,
    ROUND(AVG(jpf.salary_year_avg)::numeric, 2) AS avg_salary
FROM
    job_postings_fact AS jpf
JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE
    jpf.job_title_short = 'Data Analyst'
    AND jpf.salary_year_avg IS NOT NULL
GROUP BY
    sd.skills
ORDER BY
    avg_salary DESC
LIMIT 25;
```

Niche and specialized tools (PySpark, Bitbucket, Couchbase) showed the highest average salaries — but low demand. High salary doesn't automatically mean high opportunity.

---

### 5. Optimal Skills — High Demand AND High Paying

The most useful question: where do demand and salary intersect?

This query filtered for skills with significant demand (more than 10 postings) and sorted by average salary to find the sweet spot.

SQL, Python, and Tableau sit in that intersection for Data Analyst roles — high enough demand to be hirable, high enough salary to be worth the investment.

---

## What I Learned

- **CTEs make complex queries readable.** Breaking a query into named steps — especially when one result feeds into another — is worth the extra lines.
- **The right JOIN matters.** Using INNER JOIN for skill demand analysis keeps NULL rows out of the count. LEFT JOIN would have inflated the numbers.
- **Filter column values have to match the data exactly.** `'Data Analytics'` returns nothing. `'Data Analyst'` returns thousands of rows. Small mismatches produce silent failures — always verify against the actual values in the dataset.
- **Execution order is not the same as write order.** WHERE runs before GROUP BY, which runs before SELECT. Writing HAVING when you mean WHERE, or using a SELECT alias inside HAVING, breaks the query in ways that aren't always obvious from the error message.

---

## Conclusions

The data points to a clear starting stack for anyone targeting Data Analyst roles: **SQL first, then Python, then Tableau.**

These three skills appear consistently across both high-demand and high-salary queries. Cloud tools (Snowflake, Azure, AWS) become relevant at the senior and director level — worth building toward, but not the first priority.

If you're optimizing for getting hired at a competitive salary, the evidence in this dataset supports a focused approach over a broad one. Learn the core stack well before adding specialized tools.
