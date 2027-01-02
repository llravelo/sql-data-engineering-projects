SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'job_postings_fact';

-- Convert from one data type to another through casting
SELECT CAST(123 AS VARCHAR);
-- This should not be possible
SELECT CAST(12.9 AS INTEGER);

SELECT
    job_id,
    -- "more" unique identifier (basically concatenate with company_id)
    (CAST(job_id AS VARCHAR) || '-' || CAST(company_id AS VARCHAR)) AS job_company_id, -- Can  use CONCAT() or double pipe ||
    job_work_from_home,
    CAST(job_work_from_home AS INTEGER), -- boolean to numeric value
FROM
    job_postings_fact
-- WHERE job_work_from_home = TRUE
LIMIT 10;

SELECT
    job_posted_date,
    CAST(job_posted_date AS DATE),    -- timestamp to date only
    salary_year_avg,
    -- from double to no decimal places
    -- CAST(salary_year_avg AS BIGINT)
    CAST(salary_year_avg AS DECIMAL(10, 0)) -- assuming no values exceed 1e10 (about 10 billion dollars per year)
FROM
    job_postings_fact
WHERE salary_year_avg IS NOT NULL
LIMIT 10;

-- Alternatively, double colon (::) is supported by duckdb as syntactic sugar for casting
SELECT
    job_id,
    -- "more" unique identifier (basically concatenate with company_id)
    (job_id::VARCHAR || '-' || company_id::VARCHAR) AS job_company_id, -- Can  use CONCAT() or double pipe ||
    job_work_from_home,
    job_work_from_home::INTEGER, -- boolean to numeric value
FROM
    job_postings_fact
-- WHERE job_work_from_home = TRUE
LIMIT 10;