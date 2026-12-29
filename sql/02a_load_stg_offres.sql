-- Activer : menu Requête > Mode SQLCMD
:setvar RAW "C:\P09_Travail\P09_Emploi_Tech\raw\2026-12-22"
USE P09_Emploi_Tech;
GO
TRUNCATE TABLE stg.offres_portail_a;
BULK INSERT stg.offres_portail_a FROM '$(RAW)\offres_portail_A.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', FIELDQUOTE='"',
      ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
GO
TRUNCATE TABLE stg.offres_portail_b;
BULK INSERT stg.offres_portail_b FROM '$(RAW)\offres_portail_B.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR='|', FIELDQUOTE='"',
      ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
GO
TRUNCATE TABLE stg.offres_salon_fes;
BULK INSERT stg.offres_salon_fes FROM '$(RAW)\offres_salon_emploi_Fes_2025.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', FIELDQUOTE='"',
      ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
GO
GO
INSERT INTO ods.etl_journal_chargement(script_source, table_cible, statut, nb_lignes, date_fin)
SELECT N'02a', N'stg.offres_portail_A', 'OK', COUNT(*), SYSDATETIME() FROM stg.offres_portail_A
UNION ALL SELECT N'02a', N'stg.offres_portail_B', 'OK', COUNT(*), SYSDATETIME() FROM stg.offres_portail_B
UNION ALL SELECT N'02a', N'stg.offres_salon_fes', 'OK', COUNT(*), SYSDATETIME() FROM stg.offres_salon_fes;

SELECT 'stg.offres_portail_A' AS table_stg, COUNT(*) AS nb_lignes FROM stg.offres_portail_A
UNION ALL SELECT 'stg.offres_portail_B' AS table_stg, COUNT(*) AS nb_lignes FROM stg.offres_portail_B
UNION ALL SELECT 'stg.offres_salon_fes' AS table_stg, COUNT(*) AS nb_lignes FROM stg.offres_salon_fes;
