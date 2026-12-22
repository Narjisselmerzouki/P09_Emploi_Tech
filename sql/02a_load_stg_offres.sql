-- Menu Requête > Mode SQLCMD (obligatoire). Adapter le chemin.
:setvar RAW "C:\P09_Emploi_Tech\raw\2026-12-22"
USE P09_Emploi_Tech;
GO
TRUNCATE TABLE stg.offres_portail_a;
BULK INSERT stg.offres_portail_a FROM '$(RAW)\offres_portail_A.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', FIELDQUOTE='"',
      ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
INSERT INTO ods.etl_journal_chargement(table_cible, nb_lignes)
SELECT 'stg.offres_portail_a', COUNT(*) FROM stg.offres_portail_a;
GO
TRUNCATE TABLE stg.offres_portail_b;
BULK INSERT stg.offres_portail_b FROM '$(RAW)\offres_portail_B.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR='|', FIELDQUOTE='"',
      ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
INSERT INTO ods.etl_journal_chargement(table_cible, nb_lignes)
SELECT 'stg.offres_portail_b', COUNT(*) FROM stg.offres_portail_b;
GO
TRUNCATE TABLE stg.offres_salon_fes;
BULK INSERT stg.offres_salon_fes FROM '$(RAW)\offres_salon_emploi_Fes_2025.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', FIELDQUOTE='"',
      ROWTERMINATOR='0x0a', CODEPAGE='65001', TABLOCK);
INSERT INTO ods.etl_journal_chargement(table_cible, nb_lignes)
SELECT 'stg.offres_salon_fes', COUNT(*) FROM stg.offres_salon_fes;
GO
SELECT * FROM ods.etl_journal_chargement ORDER BY id DESC;
