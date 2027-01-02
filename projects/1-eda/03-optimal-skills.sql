/*
    Question: What are the most optimal skills for data engineers-balancing both demand and salary?
    - Create a ranking column that combines demand count and median salary to identify the most valuable skills.
    - Focus only on remote Data Engineer positions with specified annual salaries.
    Why?
    - This approach highlights skills that balance market demand and financial reward. It weighs
      core skills appropriately, rather than letting rare, outlier skills distory the results.
*/

-- Q: Wha are the parity values for salary and skill frequency (demand)

-- Approach 1: Naively multiply salary with demand count
SELECT
    sd.skills,
    -- Get the median per skill group
    -- And then, round to two decimal places
    ROUND(MEDIAN(salary_year_avg), 2) AS median_yearly_salary,
    COUNT(jpf.*) AS demand_count,
    ROUND(MEDIAN(salary_year_avg) * COUNT(jpf.*), 2) AS salary_demand_score
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE job_title_short = 'Data Engineer'
    AND job_work_from_home = TRUE
    -- MEDIAN tracks Non-null values
    -- We focus on listings with salary information
    AND jpf.salary_year_avg IS NOT NULL
-- GROUP BY sd.skill_id, sd.skill
-- each skill_id corresponds to only one skill and vice-versa
GROUP BY sd.skills
ORDER BY salary_demand_score DESC
LIMIT 25;

/*
┌────────────┬──────────────────────┬──────────────┬─────────────────────┐
│   skills   │ median_yearly_salary │ demand_count │ salary_demand_score │
│  varchar   │        double        │    int64     │       double        │
├────────────┼──────────────────────┼──────────────┼─────────────────────┤
│ python     │             135000.0 │         1133 │         152955000.0 │
│ sql        │             130000.0 │         1128 │         146640000.0 │
│ aws        │            137320.31 │          783 │        107521804.69 │
│ spark      │             140000.0 │          503 │          70420000.0 │
│ azure      │             128000.0 │          475 │          60800000.0 │
│ snowflake  │             135500.0 │          438 │          59349000.0 │
│ airflow    │             150000.0 │          386 │          57900000.0 │
│ kafka      │             145000.0 │          292 │          42340000.0 │
│ java       │             135000.0 │          303 │          40905000.0 │
│ redshift   │             130000.0 │          274 │          35620000.0 │
│ terraform  │             184000.0 │          193 │          35512000.0 │
│ databricks │             132750.0 │          266 │          35311500.0 │
│ scala      │            137290.48 │          247 │         33910749.64 │
│ git        │             140000.0 │          208 │          29120000.0 │
│ hadoop     │             135000.0 │          198 │          26730000.0 │
│ gcp        │             136000.0 │          196 │          26656000.0 │
│ nosql      │             134415.0 │          193 │          25942095.0 │
│ kubernetes │             150500.0 │          147 │          22123500.0 │
│ pyspark    │             140000.0 │          152 │          21280000.0 │
│ docker     │             135000.0 │          144 │          19440000.0 │
│ tableau    │             115000.0 │          164 │          18860000.0 │
│ mongodb    │             135750.0 │          136 │          18462000.0 │
│ r          │             134775.0 │          133 │          17925075.0 │
│ github     │             135000.0 │          127 │          17145000.0 │
│ sql server │             120000.0 │          139 │          16680000.0 │
└────────────┴──────────────────────┴──────────────┴─────────────────────┘
*/

-- Approach 2: Sum of normalised values (min-max)
-- Median yearly salary (min to max): 37_500 - 210_000
-- Demand count (min to max): 1 - 1_133
-- Could be further improved with CTEs 
SELECT
    sd.skills,
    -- Get the median per skill group
    -- And then, round to two decimal places
    ROUND(MEDIAN(salary_year_avg), 2) AS median_yearly_salary,
    COUNT(jpf.*) AS demand_count,
    -- These values were obtained manually from brief exploration
    -- however we should be able to derive normalising constant programatically
    ROUND(((MEDIAN(salary_year_avg) - 37_500) / (210_000 - 37_500)) * 50 + ((COUNT(jpf.*) - 1) / (1_133 - 1)) * 50, 2) AS salary_demand_score
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE job_title_short = 'Data Engineer'
    AND job_work_from_home = TRUE
    -- MEDIAN tracks Non-null values
    -- We focus on listings with salary information
    AND jpf.salary_year_avg IS NOT NULL
-- GROUP BY sd.skill_id, sd.skill
-- each skill_id corresponds to only one skill and vice-versa
GROUP BY sd.skills
ORDER BY salary_demand_score DESC
LIMIT 25;

/*
┌────────────┬──────────────────────┬──────────────┬─────────────────────┐
│   skills   │ median_yearly_salary │ demand_count │ salary_demand_score │
│  varchar   │        double        │    int64     │       double        │
├────────────┼──────────────────────┼──────────────┼─────────────────────┤
│ python     │             135000.0 │         1133 │               78.26 │
│ sql        │             130000.0 │         1128 │               76.59 │
│ aws        │            137320.31 │          783 │               63.47 │
│ spark      │             140000.0 │          503 │               51.88 │
│ rust       │             210000.0 │           23 │               50.97 │
│ terraform  │             184000.0 │          193 │               50.94 │
│ airflow    │             150000.0 │          386 │               49.61 │
│ snowflake  │             135500.0 │          438 │               47.71 │
│ azure      │             128000.0 │          475 │               47.17 │
│ sheets     │             196697.5 │            2 │               46.19 │
│ solidity   │             192500.0 │            3 │               45.02 │
│ golang     │             184000.0 │           39 │               44.14 │
│ kafka      │             145000.0 │          292 │               44.01 │
│ java       │             135000.0 │          303 │                41.6 │
│ spring     │             175500.0 │           33 │               41.41 │
│ next.js    │             180000.0 │            2 │               41.35 │
│ ggplot2    │             176250.0 │            2 │               40.26 │
│ scala      │            137290.48 │          247 │               39.79 │
│ databricks │             132750.0 │          266 │               39.31 │
│ gdpr       │             169615.5 │           22 │               39.22 │
│ kubernetes │             150500.0 │          147 │                39.2 │
│ ocaml      │             172500.0 │            1 │               39.13 │
│ haskell    │             172500.0 │            1 │               39.13 │
│ erlang     │             172500.0 │            1 │               39.13 │
│ redshift   │             130000.0 │          274 │               38.87 │
└────────────┴──────────────────────┴──────────────┴─────────────────────┘
*/

-- Approach 3: product of median salary and log-transformed demand
-- Skill demand grows exponentially, we want to reduce impact of high-demand skills
SELECT
    sd.skills,
    -- Get the median per skill group
    -- And then, round to two decimal places
    ROUND(MEDIAN(salary_year_avg), 2) AS median_yearly_salary,
    COUNT(jpf.*) AS demand_count,
    ROUND(LN(COUNT(jpf.*)), 2) AS demand_count_log_transformed,
    ROUND(MEDIAN(salary_year_avg) * LN(COUNT(jpf.*)), 2) AS salary_demand_score
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
WHERE job_title_short = 'Data Engineer'
    AND job_work_from_home = TRUE
    -- MEDIAN tracks Non-null values
    -- We focus on listings with salary information
    AND jpf.salary_year_avg IS NOT NULL
-- GROUP BY sd.skill_id, sd.skill
-- each skill_id corresponds to only one skill and vice-versa
GROUP BY sd.skills
ORDER BY salary_demand_score DESC
LIMIT 25;

/*
┌────────────┬──────────────────────┬──────────────┬──────────────────────────────┬─────────────────────┐
│   skills   │ median_yearly_salary │ demand_count │ demand_count_log_transformed │ salary_demand_score │
│  varchar   │        double        │    int64     │            double            │       double        │
├────────────┼──────────────────────┼──────────────┼──────────────────────────────┼─────────────────────┤
│ terraform  │             184000.0 │          193 │                         5.26 │           968334.99 │
│ python     │             135000.0 │         1133 │                         7.03 │           949404.28 │
│ aws        │            137320.31 │          783 │                         6.66 │           914983.46 │
│ sql        │             130000.0 │         1128 │                         7.03 │           913666.19 │
│ airflow    │             150000.0 │          386 │                         5.96 │           893375.61 │
│ spark      │             140000.0 │          503 │                         6.22 │           870882.62 │
│ snowflake  │             135500.0 │          438 │                         6.08 │           824140.66 │
│ kafka      │             145000.0 │          292 │                         5.68 │            823129.3 │
│ azure      │             128000.0 │          475 │                         6.16 │           788904.29 │
│ java       │             135000.0 │          303 │                         5.71 │           771353.93 │
│ scala      │            137290.48 │          247 │                         5.51 │           756386.59 │
│ kubernetes │             150500.0 │          147 │                         4.99 │            751060.1 │
│ git        │             140000.0 │          208 │                         5.34 │           747255.33 │
│ databricks │             132750.0 │          266 │                         5.58 │           741209.13 │
│ redshift   │             130000.0 │          274 │                         5.61 │           729706.65 │
│ gcp        │             136000.0 │          196 │                         5.28 │           717823.59 │
│ hadoop     │             135000.0 │          198 │                         5.29 │           713916.05 │
│ nosql      │             134415.0 │          193 │                         5.26 │            707384.5 │
│ pyspark    │             140000.0 │          152 │                         5.02 │           703343.27 │
│ golang     │             184000.0 │           39 │                         3.66 │           674095.34 │
│ docker     │             135000.0 │          144 │                         4.97 │            670924.8 │
│ mongodb    │             135750.0 │          136 │                         4.91 │            666892.9 │
│ go         │             140000.0 │          113 │                         4.73 │           661834.29 │
│ r          │             134775.0 │          133 │                         4.89 │            659096.8 │
│ rust       │             210000.0 │           23 │                         3.14 │           658453.79 │
└────────────┴──────────────────────┴──────────────┴──────────────────────────────┴─────────────────────┘
*/

/*
Results Summary (top 5 optimal skills):
- python, sql, and aws dominate across three approaches
- After log transforming demand, terraform becomes the most 'optimal skill'
+------+-----------------+----------------------+---------------------+
| Rank | Salary x Demand | Min-max Weighted Sum | Salary x ln(Demand) |
+------+-----------------+----------------------+---------------------+
| 1    | python          | python               | terraform           |
| 2    | sql             | sql                  | python              |
| 3    | aws             | aws                  | aws                 |
| 4    | spark           | spark                | sql                 |
| 5    | azure           | rust                 | airflow             |
+------+-----------------+----------------------+---------------------+
*/