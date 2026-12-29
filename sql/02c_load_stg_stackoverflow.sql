-- Activer : menu Requête > Mode SQLCMD
:setvar RAW "C:\P09_Travail\P09_Emploi_Tech\raw\2026-12-22"
USE P09_Emploi_Tech;
GO
TRUNCATE TABLE stg.so_2023;
BULK INSERT stg.so_2023 FROM '$(RAW)\so_2023.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDQUOTE='"', ROWTERMINATOR='0x0a',
      CODEPAGE='65001', TABLOCK);
GO
TRUNCATE TABLE stg.so_2024;
BULK INSERT stg.so_2024 FROM '$(RAW)\so_2024.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDQUOTE='"', ROWTERMINATOR='0x0a',
      CODEPAGE='65001', TABLOCK);
GO
TRUNCATE TABLE stg.so_2025;
BULK INSERT stg.so_2025 FROM '$(RAW)\so_2025.csv'
WITH (FORMAT='CSV', FIRSTROW=2, FIELDQUOTE='"', ROWTERMINATOR='0x0a',
      CODEPAGE='65001', TABLOCK);
GO
GO
INSERT INTO ods.etl_journal_chargement(script_source, table_cible, statut, nb_lignes, date_fin)
SELECT N'02c', N'stg.so_2023', 'OK', COUNT(*), SYSDATETIME() FROM stg.so_2023
UNION ALL SELECT N'02c', N'stg.so_2024', 'OK', COUNT(*), SYSDATETIME() FROM stg.so_2024
UNION ALL SELECT N'02c', N'stg.so_2025', 'OK', COUNT(*), SYSDATETIME() FROM stg.so_2025;

SELECT 'stg.so_2023' AS table_stg, COUNT(*) AS nb_lignes FROM stg.so_2023
UNION ALL SELECT 'stg.so_2024' AS table_stg, COUNT(*) AS nb_lignes FROM stg.so_2024
UNION ALL SELECT 'stg.so_2025' AS table_stg, COUNT(*) AS nb_lignes FROM stg.so_2025;
