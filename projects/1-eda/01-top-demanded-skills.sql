/*
  What are the most in-demand skills for data engineers?
  Focus on remote job postings
  Why?
    - Retrieves the top 10 skills with the highest demand in the
      remote job market, providing insights into the most valuable
      skills for data engineers seeking remote work.
*/

SELECT
    sd.skills,
    -- Count rows for each skill group (total demand for that skill)
    COUNT(jpf.*) AS demand_count
FROM job_postings_fact AS jpf
-- LEFT JOIN is probably fine as well
-- However, we don't care about listings with no skills
-- And orphaned skill_id, if it exists, since we can't know what skill it refers to)
INNER JOIN skills_job_dim AS sjd
    ON jpf.job_id = sjd.job_id
INNER JOIN skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
/*
  Assumes job_title_short = 'Data Engineer' adequately
  captures relevant data engineering roles.

  Alternatively, keyword matching on job_title may capture
  additional relevant roles but requires further exploration
  and validation.
*/
WHERE jpf.job_title_short = 'Data Engineer' AND jpf.job_work_from_home = TRUE
GROUP BY sjd.skill_id, sd.skills
ORDER BY COUNT(jpf.*) DESC
LIMIT 10;