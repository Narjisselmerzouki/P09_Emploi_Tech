USE master;
GO
IF DB_ID('P09_Emploi_Tech') IS NULL
    CREATE DATABASE P09_Emploi_Tech COLLATE Latin1_General_100_CI_AS_SC_UTF8; -- accents JSON
GO
USE P09_Emploi_Tech;
GO
IF SCHEMA_ID('stg') IS NULL EXEC('CREATE SCHEMA stg');
IF SCHEMA_ID('ods') IS NULL EXEC('CREATE SCHEMA ods');
IF SCHEMA_ID('dw')  IS NULL EXEC('CREATE SCHEMA dw');
GO
IF OBJECT_ID('ods.etl_journal_chargement') IS NULL
CREATE TABLE ods.etl_journal_chargement (
    id INT IDENTITY PRIMARY KEY, table_cible SYSNAME, nb_lignes INT,
    date_chargement DATETIME2 DEFAULT SYSDATETIME());
IF OBJECT_ID('ods.etl_rejets') IS NULL
CREATE TABLE ods.etl_rejets (
    id INT IDENTITY PRIMARY KEY, source NVARCHAR(100), ligne_brute NVARCHAR(MAX),
    motif NVARCHAR(400), date_rejet DATETIME2 DEFAULT SYSDATETIME());
GO
DROP TABLE IF EXISTS stg.offres_portail_a, stg.offres_portail_b, stg.offres_salon_fes,
                     stg.laureats, stg.remotive_jobs, stg.github_repos;
CREATE TABLE stg.offres_portail_a (
    ref NVARCHAR(MAX), date_publication NVARCHAR(MAX), intitule NVARCHAR(MAX),
    entreprise NVARCHAR(MAX), ville NVARCHAR(MAX), contrat NVARCHAR(MAX),
    salaire NVARCHAR(MAX), competences NVARCHAR(MAX));
SELECT * INTO stg.offres_portail_b FROM stg.offres_portail_a;
SELECT * INTO stg.offres_salon_fes FROM stg.offres_portail_a;
CREATE TABLE stg.laureats (
    promo NVARCHAR(MAX), filiere NVARCHAR(MAX), premier_emploi_mois NVARCHAR(MAX),
    poste NVARCHAR(MAX), ville NVARCHAR(MAX), competences NVARCHAR(MAX));
CREATE TABLE stg.remotive_jobs (
    id NVARCHAR(MAX), title NVARCHAR(MAX), company_name NVARCHAR(MAX), category NVARCHAR(MAX),
    job_type NVARCHAR(MAX), publication_date NVARCHAR(MAX), location NVARCHAR(MAX),
    salary NVARCHAR(MAX), tags NVARCHAR(MAX), url NVARCHAR(MAX));
CREATE TABLE stg.github_repos (
    technologie NVARCHAR(MAX), total_count NVARCHAR(MAX), repo_id NVARCHAR(MAX),
    full_name NVARCHAR(MAX), language NVARCHAR(MAX), stargazers_count NVARCHAR(MAX),
    forks_count NVARCHAR(MAX), open_issues_count NVARCHAR(MAX), pushed_at NVARCHAR(MAX));
GO
