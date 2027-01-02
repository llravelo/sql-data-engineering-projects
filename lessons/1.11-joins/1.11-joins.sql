SELECT
    COUNT(*) as total_rows
FROM
    job_postings_fact;

SELECT
    -- You can reference columns from both tables using just column names in the SELECT clause
    -- as long as the reference is unambiguous
    -- Otherwise, you can use table aliases to disambiguate column references
    job_id,
    job_title_short,
    -- Left join preserves all rows from the left table, regardless of whether there is a matching row in the right table
    -- We pick the left table (job_postings_fact) for cases where there is no matching company_id in the company_dim table
    jpf.company_id,
    name as company_name,
    job_location
FROM
    job_postings_fact AS jpf
LEFT JOIN company_dim AS cd
    ON jpf.company_id = cd.company_id
LIMIT 10;
-- LIMIT ALL; -- Total rows should be the same as job_postings_fact table
              -- Assuming that each row on left table zero or one matching row on the right table
              -- When there's more than one matching row,
              -- the left join will produce multiple rows for the same row on the left table

SELECT
    job_id,
    job_title_short,
    name as company_name,
    job_location
FROM
    job_postings_fact AS jpf
INNER JOIN company_dim as cd
    ON jpf.company_id = cd.company_id
LIMIT 10;
-- LIMIT ALL; -- Returned 1615930 rows same as the left join

SELECT
    job_id,
    job_title_short,
    name as company_name,
    job_location
FROM
    job_postings_fact AS jpf
    -- FULL OUTER JOIN / FULL JOIN
FULL OUTER JOIN company_dim as cd
    ON jpf.company_id = cd.company_id
LIMIT 10;
-- LIMIT ALL;

-- Challenge 1: Enumerate all job listings per skill, preserving job listings with no skills required
SELECT
    jpf.job_id,
    job_title_short,
    skills,
    sd.type
FROM job_postings_fact as jpf
-- Left join job postings to skills job
-- As there are multiple skills per job
-- Duplicate rows for one job listing will be created
LEFT JOIN skills_job_dim as skd
    ON jpf.job_id = skd.job_id
-- Left join resulting table to skills dim
LEFT JOIN skills_dim as sd
    ON skd.skill_id = sd.skill_id
LIMIT ALL;

-- Playground, what are the most paying skills?
SELECT
    -- jpf.job_id,
    -- job_title_short,
    skills,
    sd.type,
    COUNT(*) as job_count,
    -- ROUND(AVG(salary_year_avg), 2) as avg_yearly_salary,
    -- ROUND(AVG(salary_hour_avg), 2) as avg_hourly_salary,

    -- Coalesce salary_year_avg and salary_hour_avg into a single hourly_rate before aggregation
    -- This works because salary_year_avg and salary_hour_avg is mutually exclusive
    ROUND(AVG(COALESCE(salary_year_avg / (52 * 40), salary_hour_avg)), 2)
        as hourly_rate
FROM job_postings_fact as jpf
-- Inner join job postings to skills job, we only care about jobs with skill attributes
-- As there are multiple skills per job
-- Duplicate rows for one job listing will be created
INNER JOIN skills_job_dim as skd
    ON jpf.job_id = skd.job_id
-- LEFT JOIN preserves skill ids with no matching skills
-- However, let's assume that will not happen for now and do an INNER JOIN
INNER JOIN skills_dim as sd
    ON skd.skill_id = sd.skill_id
WHERE jpf.salary_year_avg IS NOT NULL OR jpf.salary_hour_avg IS NOT NULL
-- Group by unique combination of skills and type
GROUP BY skills, sd.type
-- ORDER BY avg_yearly_salary, avg_hourly_salary
ORDER BY hourly_rate DESC, job_count DESC
LIMIT ALL;

-- Playground 2: List number of skills per job posting
SELECT
    jpf.job_id,
    job_title_short,
    COUNT(skill_id) as skill_count,
FROM job_postings_fact as jpf
-- Some jobs may have no skills, we preserve them anyway
LEFT JOIN skills_job_dim as skd
    ON jpf.job_id = skd.job_id
GROUP BY jpf.job_id, jpf.job_title_short
LIMIT ALL;