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

SELECT
    sd.skills,
    -- Coalesce listings with salary information into a normalised hourly rate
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
    -- Skill frequency for salary disclosing positions
    COUNT(jpf.*) AS skill_frequency
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE job_title_short = 'Data Engineer'
    AND job_work_from_home = TRUE
    -- TODO: Decide with justification
    -- Option A: Filter positions that disclose salary (skill frequency reports only on these positions)
    -- Option B: Do not filter positions, MEDIAN is unaffected as it ignores NULL values
    -- AND (jpf.salary_year_avg IS NOT NULL OR jpf.salary_hour_avg IS NOT NULL)
-- GROUP BY sd.skill_id, sd.skill
-- each skill_id corresponds to only one skill and vice-versa
GROUP BY sd.skills
ORDER BY median_hourly_rate DESC;
