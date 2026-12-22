-- Menu Requête > Mode SQLCMD (obligatoire). Adapter le chemin.
:setvar RAW "C:\P09_Emploi_Tech\raw\2026-12-22"
USE P09_Emploi_Tech;
GO
DECLARE @r NVARCHAR(MAX) =
    (SELECT BulkColumn FROM OPENROWSET(BULK '$(RAW)\remotive_jobs.json', SINGLE_CLOB) x);
TRUNCATE TABLE stg.remotive_jobs;
INSERT INTO stg.remotive_jobs
SELECT * FROM OPENJSON(@r, '$.jobs') WITH (
    id NVARCHAR(MAX), title NVARCHAR(MAX), company_name NVARCHAR(MAX), category NVARCHAR(MAX),
    job_type NVARCHAR(MAX), publication_date NVARCHAR(MAX),
    location NVARCHAR(MAX) '$.candidate_required_location',
    salary NVARCHAR(MAX), tags NVARCHAR(MAX) AS JSON, url NVARCHAR(MAX));

DECLARE @g NVARCHAR(MAX) =
    (SELECT BulkColumn FROM OPENROWSET(BULK '$(RAW)\github_repos.json', SINGLE_CLOB) x);
TRUNCATE TABLE stg.github_repos;
INSERT INTO stg.github_repos
SELECT t.technologie, t.total_count, i.*
FROM OPENJSON(@g) WITH (
        technologie NVARCHAR(MAX), total_count NVARCHAR(MAX) '$.reponse.total_count',
        items NVARCHAR(MAX) '$.reponse.items' AS JSON) t
CROSS APPLY OPENJSON(t.items) WITH (
        id NVARCHAR(MAX), full_name NVARCHAR(MAX), language NVARCHAR(MAX),
        stargazers_count NVARCHAR(MAX), forks_count NVARCHAR(MAX),
        open_issues_count NVARCHAR(MAX), pushed_at NVARCHAR(MAX)) i;

INSERT INTO ods.etl_journal_chargement(table_cible, nb_lignes)
SELECT 'stg.remotive_jobs', COUNT(*) FROM stg.remotive_jobs
UNION ALL SELECT 'stg.github_repos', COUNT(*) FROM stg.github_repos;
SELECT * FROM ods.etl_journal_chargement ORDER BY id DESC;
