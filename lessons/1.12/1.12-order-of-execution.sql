/*
  - Find the top 10 companies for posting jobs
  - They must have >3000 postings
  - Limit this to only US jobs 
*/

-- SELECT is usually written first
-- SELECT is executed after FROM/JOIN > FILTER > GROUPING/AGGREGATION and group filters
-- Afterwards, rows are sorted and limited if applicable

SELECT
    -- Normally, SELECT aliases can't be reused downstream because it is executed last
    -- However, duckdb specifically supports this pattern
    -- Do not expect it to be applicable in other database engines
    cd.name AS company_name,
    COUNT(jpf.*) AS posting_count
FROM job_postings_fact as jpf
LEFT JOIN company_dim as cd
    ON jpf.company_id = cd.company_id
WHERE jpf.job_country = 'United States'
GROUP BY cd.name
HAVING COUNT(jpf.*) > 3000;