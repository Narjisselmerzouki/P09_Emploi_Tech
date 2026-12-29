USE P09_Emploi_Tech;
GO
-- 1. Comptages
SELECT 'stg.offres_portail_A' AS table_stg, COUNT(*) AS nb_lignes FROM stg.offres_portail_A
UNION ALL SELECT 'stg.offres_portail_B' AS table_stg, COUNT(*) AS nb_lignes FROM stg.offres_portail_B
UNION ALL SELECT 'stg.offres_salon_fes' AS table_stg, COUNT(*) AS nb_lignes FROM stg.offres_salon_fes
UNION ALL SELECT 'stg.laureats_json' AS table_stg, COUNT(*) AS nb_lignes FROM stg.laureats_json
UNION ALL SELECT 'stg.remotive_json' AS table_stg, COUNT(*) AS nb_lignes FROM stg.remotive_json
UNION ALL SELECT 'stg.github_json' AS table_stg, COUNT(*) AS nb_lignes FROM stg.github_json
UNION ALL SELECT 'stg.so_2023' AS table_stg, COUNT(*) AS nb_lignes FROM stg.so_2023
UNION ALL SELECT 'stg.so_2024' AS table_stg, COUNT(*) AS nb_lignes FROM stg.so_2024
UNION ALL SELECT 'stg.so_2025' AS table_stg, COUNT(*) AS nb_lignes FROM stg.so_2025;

-- 2. Accents (Fès, Montréal)
SELECT DISTINCT ville FROM stg.laureats_json ORDER BY ville;

-- 3. Aperçus : chaque valeur doit être dans la bonne colonne
SELECT TOP 5 * FROM stg.offres_portail_A;
SELECT TOP 5 * FROM stg.offres_portail_B;
SELECT TOP 5 * FROM stg.offres_salon_fes;
SELECT TOP 5 * FROM stg.laureats_json;
SELECT TOP 5 * FROM stg.remotive_json;
SELECT TOP 5 * FROM stg.github_json;
SELECT TOP 5 ResponseId, Country, DevType, LanguageHaveWorkedWith FROM stg.so_2023;
SELECT TOP 5 ResponseId, Country, DevType, LanguageHaveWorkedWith FROM stg.so_2024;
SELECT TOP 5 ResponseId, Country, DevType, LanguageHaveWorkedWith FROM stg.so_2025;
