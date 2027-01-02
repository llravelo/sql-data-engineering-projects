/*
  Question: What are the highest-paying skills for data engineers?
  - Calculate the median salary for each skill required in data engineer positions
  - Focus on remote positions with specified salaries
  - Include skill frequency to identify both salary and demand
  - Why?
    - Helps identify which skills command the highest compensation
      while also showing how common those skills are,
      providing a more complete picture for skill development priorities.
    - The median is used instead of average to reduce the impact of outlier salaries.
*/

-- Approach 1: Focusing only on listings with salary_year_avg
SELECT
    sd.skills,
    -- Get the median per skill group
    -- And then, round to two decimal places
    ROUND(MEDIAN(salary_year_avg), 2) AS median_yearly_salary,
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE job_title_short = 'Data Engineer'
    AND job_work_from_home = TRUE
    -- MEDIAN tracks Non-null values
    -- We focus only on salary disclosing (yearly) positions, not including demand for salary undisclosed positions
    AND jpf.salary_year_avg IS NOT NULL
-- GROUP BY sd.skill_id, sd.skill
-- each skill_id corresponds to only one skill and vice-versa
GROUP BY sd.skills
ORDER BY median_yearly_salary DESC
LIMIT 25;

-- Approach 2: Including listings with salary_hour_avg and salary_year_avg
-- Normalize into hourly_rate based on a 52-week 40 hour workweek
SELECT
    sd.skills,
    -- Coalesce salary_year_avg and salary_hour_avg into a unified hourly_rate column
    -- And then, get the median per skill group
    -- And then, round to two decimal places
    ROUND(
      MEDIAN(
        COALESCE(
          (salary_year_avg)/ (52 * 40),
          salary_hour_avg
        )
      ), 2
    ) AS median_hourly_rate,
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE job_title_short = 'Data Engineer'
    AND job_work_from_home = TRUE
    -- MEDIAN tracks Non-null values
    -- We focus only on salary disclosing positions, not including demand for salary undisclosed positions
    AND (jpf.salary_year_avg IS NOT NULL OR jpf.salary_hour_avg IS NOT NULL)
-- GROUP BY sd.skill_id, sd.skill
-- each skill_id corresponds to only one skill and vice-versa
GROUP BY sd.skills
ORDER BY median_hourly_rate DESC, demand_count DESC
LIMIT 25;