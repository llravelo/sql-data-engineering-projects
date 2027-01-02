/*
    Database Hierarchy:
    - data_jobs (database)
        - main (schema)
            - job_postings_fact (table)
            - company_dim (table)
            - skill_dim (table)
    
    Schemas (the workspace) can also contain
        - views - virtual tables that are defined by a query e.g.
            - company_info_view
        - semantic layer - a layer that defines business logic and relationships between tables and views
            - company_job_count_macro (functions/macros)
            - avg_salary_usd (metrics)
            - is_remote_role (business logic)

    A database can have multiple schemas. It also has important properties such as:
        - Security
            - users - identities that can authenticate and access the database.
            - roles - named collections of privileges that can be assigned to users or other roles.
            - permissions - rules that define what users and roles can do in the database
        - Metadata
            - information schema - a schema that contains metadata about the database, schemas, tables, columns, etc.
            - System catalogs - system-maintained tables and views containing database metadata
        - Storage - mechanisms that store the data in the database, such as tablespaces, files, and blocks
            - Tablespaces - logical storage units that group related data files together
            - Physical files - files that store the actual data on disk
*/

SELECT
    job_id,
    job_title_short,
    salary_year_avg,
    salary_hour_avg,
    company_id
FROM
    data_jobs.main.job_postings_fact
WHERE
    (salary_year_avg IS NOT NULL OR salary_hour_avg IS NOT NULL)
    AND
    company_id = 4610
LIMIT 10;

SELECT *
FROM information_schema.tables
WHERE table_catalog = 'data_jobs';