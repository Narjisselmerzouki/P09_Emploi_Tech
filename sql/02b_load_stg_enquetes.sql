-- Menu Requête > Mode SQLCMD (obligatoire). Adapter le chemin.
:setvar RAW "C:\P09_Emploi_Tech\raw\2026-12-22"
USE P09_Emploi_Tech;
GO
DECLARE @j NVARCHAR(MAX) =
    (SELECT BulkColumn FROM OPENROWSET(BULK '$(RAW)\enquete_insertion_laureats.json', SINGLE_CLOB) x);
SET @j = REPLACE(@j, NCHAR(65279), N'');
TRUNCATE TABLE stg.laureats;
INSERT INTO stg.laureats
SELECT * FROM OPENJSON(@j) WITH (
    promo NVARCHAR(MAX), filiere NVARCHAR(MAX), premier_emploi_mois NVARCHAR(MAX),
    poste NVARCHAR(MAX), ville NVARCHAR(MAX), competences NVARCHAR(MAX) AS JSON);
INSERT INTO ods.etl_journal_chargement(table_cible, nb_lignes)
SELECT 'stg.laureats', COUNT(*) FROM stg.laureats;
GO
-- Stack Overflow : la table est créée à partir de l'en-tête de chaque CSV
CREATE OR ALTER PROCEDURE stg.usp_load_so @fichier NVARCHAR(400), @table SYSNAME
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @h NVARCHAR(MAX), @sql NVARCHAR(MAX), @cols NVARCHAR(MAX),
                @t NVARCHAR(300) = N'stg.' + QUOTENAME(@table);
        SET @sql = N'SELECT @h = LEFT(BulkColumn, CHARINDEX(CHAR(10), BulkColumn) - 1)
                     FROM OPENROWSET(BULK ''' + @fichier + N''', SINGLE_CLOB) x;';
        EXEC sp_executesql @sql, N'@h NVARCHAR(MAX) OUTPUT', @h OUTPUT;
        SET @h = REPLACE(REPLACE(REPLACE(@h, CHAR(13), ''), '"', ''), NCHAR(65279), '');
        SELECT @cols = STRING_AGG(CAST(QUOTENAME(value) + N' NVARCHAR(MAX)' AS NVARCHAR(MAX)), N',')
                       WITHIN GROUP (ORDER BY ordinal)
        FROM STRING_SPLIT(@h, ',', 1);
        SET @sql = N'DROP TABLE IF EXISTS ' + @t + N'; CREATE TABLE ' + @t + N'(' + @cols + N');
            BULK INSERT ' + @t + N' FROM ''' + @fichier + N'''
            WITH (FORMAT=''CSV'', FIRSTROW=2, FIELDQUOTE=''"'', ROWTERMINATOR=''0x0a'',
                  CODEPAGE=''65001'', TABLOCK);
            INSERT INTO ods.etl_journal_chargement(table_cible, nb_lignes)
            SELECT ''stg.' + @table + N''', COUNT(*) FROM ' + @t + N';';
        EXEC sp_executesql @sql;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO
EXEC stg.usp_load_so N'$(RAW)\so_2023.csv', N'so_2023';
EXEC stg.usp_load_so N'$(RAW)\so_2024.csv', N'so_2024';
EXEC stg.usp_load_so N'$(RAW)\so_2025.csv', N'so_2025';
SELECT * FROM ods.etl_journal_chargement ORDER BY id DESC;
