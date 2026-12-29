-- Activer : menu Requête > Mode SQLCMD
:setvar RAW "C:\P09_Travail\P09_Emploi_Tech\raw\2026-12-22"
USE P09_Emploi_Tech;
GO
DECLARE @j NVARCHAR(MAX) =
    (SELECT BulkColumn FROM OPENROWSET(BULK '$(RAW)\enquete_insertion_laureats.json', SINGLE_CLOB) x);
SET @j = REPLACE(@j, NCHAR(65279), N'');
TRUNCATE TABLE stg.laureats_json;
INSERT INTO stg.laureats_json (promo, filiere, premier_emploi_mois, poste, ville, competences_json)
SELECT * FROM OPENJSON(@j) WITH (
    promo NVARCHAR(50), filiere NVARCHAR(150), premier_emploi_mois NVARCHAR(50),
    poste NVARCHAR(255), ville NVARCHAR(150), competences NVARCHAR(MAX) AS JSON);
GO
DECLARE @r NVARCHAR(MAX) =
    (SELECT BulkColumn FROM OPENROWSET(BULK '$(RAW)\remotive_jobs.json', SINGLE_CLOB) x);
TRUNCATE TABLE stg.remotive_json;
INSERT INTO stg.remotive_json (job_id, title, company_name, category, tags_json, job_type,
    publication_date, candidate_required_location, salary, url)
SELECT * FROM OPENJSON(@r, '$.jobs') WITH (
    id NVARCHAR(50), title NVARCHAR(255), company_name NVARCHAR(255), category NVARCHAR(150),
    tags NVARCHAR(MAX) AS JSON, job_type NVARCHAR(100), publication_date NVARCHAR(100),
    candidate_required_location NVARCHAR(255), salary NVARCHAR(150), url NVARCHAR(500));
GO
DECLARE @g NVARCHAR(MAX) =
    (SELECT BulkColumn FROM OPENROWSET(BULK '$(RAW)\github_repos.json', SINGLE_CLOB) x);
TRUNCATE TABLE stg.github_json;
INSERT INTO stg.github_json (technologie, total_count_tech, repo_id, full_name, language,
    stargazers_count, forks_count, created_at, updated_at, topics_json)
SELECT t.technologie, t.total_count, i.*
FROM OPENJSON(@g) WITH (
        technologie NVARCHAR(100), total_count NVARCHAR(50) '$.reponse.total_count',
        items NVARCHAR(MAX) '$.reponse.items' AS JSON) t
CROSS APPLY OPENJSON(t.items) WITH (
        id NVARCHAR(50), full_name NVARCHAR(255), language NVARCHAR(100),
        stargazers_count NVARCHAR(50), forks_count NVARCHAR(50), created_at NVARCHAR(100),
        updated_at NVARCHAR(100), topics NVARCHAR(MAX) AS JSON) i;
GO
INSERT INTO ods.etl_journal_chargement(script_source, table_cible, statut, nb_lignes, date_fin)
SELECT N'02b', N'stg.laureats_json', 'OK', COUNT(*), SYSDATETIME() FROM stg.laureats_json
UNION ALL SELECT N'02b', N'stg.remotive_json', 'OK', COUNT(*), SYSDATETIME() FROM stg.remotive_json
UNION ALL SELECT N'02b', N'stg.github_json', 'OK', COUNT(*), SYSDATETIME() FROM stg.github_json;

SELECT 'stg.laureats_json' AS table_stg, COUNT(*) AS nb_lignes FROM stg.laureats_json
UNION ALL SELECT 'stg.remotive_json' AS table_stg, COUNT(*) AS nb_lignes FROM stg.remotive_json
UNION ALL SELECT 'stg.github_json' AS table_stg, COUNT(*) AS nb_lignes FROM stg.github_json;
