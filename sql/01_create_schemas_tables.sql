-- ============================================================================
-- P09 - Observatoire de l'emploi tech (EIDIA - UEMF)
-- 01_create_schemas_tables.sql
-- Role : Creation de la base, des 4 schemas, des 9 tables STG
--        et du journal de chargement ods.etl_journal_chargement
-- Note : Reexecuter ce script reinitialise les tables stg.* (videes),
--        mais conserve l'historique de ods.etl_journal_chargement.
-- ============================================================================

USE master;
GO

-- Creation de la base en UTF-8 (SQL Server 2019+) pour OPENROWSET SINGLE_CLOB
IF DB_ID(N'P09_Emploi_Tech') IS NULL
BEGIN
    CREATE DATABASE P09_Emploi_Tech
    COLLATE French_100_CI_AS_SC_UTF8;
END
GO

USE P09_Emploi_Tech;
GO

SET NOCOUNT ON;
GO

-- ============================================================================
-- 1. Schemas de l'architecture Medallion / Data Warehouse
-- ============================================================================
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'stg') EXEC(N'CREATE SCHEMA stg');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'ods') EXEC(N'CREATE SCHEMA ods');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'dw')  EXEC(N'CREATE SCHEMA dw');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'sec') EXEC(N'CREATE SCHEMA sec');
GO

-- ============================================================================
-- 2. Journal de tracabilite des chargements ETL (conserve entre executions)
-- ============================================================================
IF OBJECT_ID(N'ods.etl_journal_chargement', N'U') IS NULL
BEGIN
    CREATE TABLE ods.etl_journal_chargement (
        log_id          INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        script_source   NVARCHAR(100)     NOT NULL,
        table_cible     NVARCHAR(128)     NOT NULL,
        statut          VARCHAR(20)       NOT NULL
            CONSTRAINT CK_etl_journal_statut CHECK (statut IN ('OK', 'ERREUR')),
        nb_lignes       INT               NULL,
        date_debut      DATETIME2(3)      NOT NULL DEFAULT SYSDATETIME(),
        date_fin        DATETIME2(3)      NULL,
        duree_ms        AS DATEDIFF(MILLISECOND, date_debut, date_fin),
        code_erreur     INT               NULL,
        message_erreur  NVARCHAR(MAX)     NULL
    );
END
GO

-- ============================================================================
-- 3. STG : Offres locales (8 colonnes exactes des CSV, sans colonne ajoutee)
-- ============================================================================
DROP TABLE IF EXISTS stg.offres_portail_A;
CREATE TABLE stg.offres_portail_A (
    ref              NVARCHAR(100) NULL,
    intitule         NVARCHAR(255) NULL,
    entreprise       NVARCHAR(255) NULL,
    ville            NVARCHAR(150) NULL,
    salaire          NVARCHAR(150) NULL,
    competences      NVARCHAR(MAX) NULL,
    date_publication NVARCHAR(100) NULL,
    contrat          NVARCHAR(100) NULL
);

DROP TABLE IF EXISTS stg.offres_portail_B;
CREATE TABLE stg.offres_portail_B (
    ref              NVARCHAR(100) NULL,
    intitule         NVARCHAR(255) NULL,
    entreprise       NVARCHAR(255) NULL,
    ville            NVARCHAR(150) NULL,
    salaire          NVARCHAR(150) NULL,
    competences      NVARCHAR(MAX) NULL,
    date_publication NVARCHAR(100) NULL,
    contrat          NVARCHAR(100) NULL
);

DROP TABLE IF EXISTS stg.offres_salon_fes;
CREATE TABLE stg.offres_salon_fes (
    ref              NVARCHAR(100) NULL,
    intitule         NVARCHAR(255) NULL,
    entreprise       NVARCHAR(255) NULL,
    ville            NVARCHAR(150) NULL,
    salaire          NVARCHAR(150) NULL,
    competences      NVARCHAR(MAX) NULL,
    date_publication NVARCHAR(100) NULL,
    contrat          NVARCHAR(100) NULL
);

-- ============================================================================
-- 4. STG : Sources JSON (enquete laureats + API Remotive + API GitHub)
-- ============================================================================
DROP TABLE IF EXISTS stg.laureats_json;
CREATE TABLE stg.laureats_json (
    promo               NVARCHAR(50)  NULL,
    filiere             NVARCHAR(150) NULL,
    premier_emploi_mois NVARCHAR(50)  NULL,
    poste               NVARCHAR(255) NULL,
    ville               NVARCHAR(150) NULL,
    competences_json    NVARCHAR(MAX) NULL,
    date_chargement     DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);

DROP TABLE IF EXISTS stg.remotive_json;
CREATE TABLE stg.remotive_json (
    job_id                      NVARCHAR(50)  NULL,
    title                       NVARCHAR(255) NULL,
    company_name                NVARCHAR(255) NULL,
    category                    NVARCHAR(150) NULL,
    tags_json                   NVARCHAR(MAX) NULL,
    job_type                    NVARCHAR(100) NULL,
    publication_date            NVARCHAR(100) NULL,
    candidate_required_location NVARCHAR(255) NULL,
    salary                      NVARCHAR(150) NULL,
    url                         NVARCHAR(500) NULL,
    date_chargement             DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);

DROP TABLE IF EXISTS stg.github_json;
CREATE TABLE stg.github_json (
    technologie      NVARCHAR(100) NULL,
    total_count_tech NVARCHAR(50)  NULL,
    repo_id          NVARCHAR(50)  NULL,
    full_name        NVARCHAR(255) NULL,
    language         NVARCHAR(100) NULL,
    stargazers_count NVARCHAR(50)  NULL,
    forks_count      NVARCHAR(50)  NULL,
    created_at       NVARCHAR(100) NULL,
    updated_at       NVARCHAR(100) NULL,
    topics_json      NVARCHAR(MAX) NULL,
    date_chargement  DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);

-- ============================================================================
-- 5. STG : Stack Overflow 2023 (84 colonnes exactes du CSV)
-- ============================================================================
DROP TABLE IF EXISTS stg.so_2023;
CREATE TABLE stg.so_2023 (
    ResponseId                              NVARCHAR(MAX) NULL, -- 1
    Q120                                    NVARCHAR(MAX) NULL, -- 2
    MainBranch                              NVARCHAR(MAX) NULL, -- 3
    Age                                     NVARCHAR(MAX) NULL, -- 4
    Employment                              NVARCHAR(MAX) NULL, -- 5
    RemoteWork                              NVARCHAR(MAX) NULL, -- 6
    CodingActivities                        NVARCHAR(MAX) NULL, -- 7
    EdLevel                                 NVARCHAR(MAX) NULL, -- 8
    LearnCode                               NVARCHAR(MAX) NULL, -- 9
    LearnCodeOnline                         NVARCHAR(MAX) NULL, -- 10
    LearnCodeCoursesCert                    NVARCHAR(MAX) NULL, -- 11
    YearsCode                               NVARCHAR(MAX) NULL, -- 12
    YearsCodePro                            NVARCHAR(MAX) NULL, -- 13
    DevType                                 NVARCHAR(MAX) NULL, -- 14
    OrgSize                                 NVARCHAR(MAX) NULL, -- 15
    PurchaseInfluence                       NVARCHAR(MAX) NULL, -- 16
    TechList                                NVARCHAR(MAX) NULL, -- 17
    BuyNewTool                              NVARCHAR(MAX) NULL, -- 18
    Country                                 NVARCHAR(MAX) NULL, -- 19
    Currency                                NVARCHAR(MAX) NULL, -- 20
    CompTotal                               NVARCHAR(MAX) NULL, -- 21
    LanguageHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 22
    LanguageWantToWorkWith                  NVARCHAR(MAX) NULL, -- 23
    DatabaseHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 24
    DatabaseWantToWorkWith                  NVARCHAR(MAX) NULL, -- 25
    PlatformHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 26
    PlatformWantToWorkWith                  NVARCHAR(MAX) NULL, -- 27
    WebframeHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 28
    WebframeWantToWorkWith                  NVARCHAR(MAX) NULL, -- 29
    MiscTechHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 30
    MiscTechWantToWorkWith                  NVARCHAR(MAX) NULL, -- 31
    ToolsTechHaveWorkedWith                 NVARCHAR(MAX) NULL, -- 32
    ToolsTechWantToWorkWith                 NVARCHAR(MAX) NULL, -- 33
    NEWCollabToolsHaveWorkedWith            NVARCHAR(MAX) NULL, -- 34
    NEWCollabToolsWantToWorkWith            NVARCHAR(MAX) NULL, -- 35
    [OpSysPersonal use]                     NVARCHAR(MAX) NULL, -- 36
    [OpSysProfessional use]                 NVARCHAR(MAX) NULL, -- 37
    OfficeStackAsyncHaveWorkedWith          NVARCHAR(MAX) NULL, -- 38
    OfficeStackAsyncWantToWorkWith          NVARCHAR(MAX) NULL, -- 39
    OfficeStackSyncHaveWorkedWith           NVARCHAR(MAX) NULL, -- 40
    OfficeStackSyncWantToWorkWith           NVARCHAR(MAX) NULL, -- 41
    AISearchHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 42
    AISearchWantToWorkWith                  NVARCHAR(MAX) NULL, -- 43
    AIDevHaveWorkedWith                     NVARCHAR(MAX) NULL, -- 44
    AIDevWantToWorkWith                     NVARCHAR(MAX) NULL, -- 45
    NEWSOSites                              NVARCHAR(MAX) NULL, -- 46
    SOVisitFreq                             NVARCHAR(MAX) NULL, -- 47
    SOAccount                               NVARCHAR(MAX) NULL, -- 48
    SOPartFreq                              NVARCHAR(MAX) NULL, -- 49
    SOComm                                  NVARCHAR(MAX) NULL, -- 50
    SOAI                                    NVARCHAR(MAX) NULL, -- 51
    AISelect                                NVARCHAR(MAX) NULL, -- 52
    AISent                                  NVARCHAR(MAX) NULL, -- 53
    AIAcc                                   NVARCHAR(MAX) NULL, -- 54
    AIBen                                   NVARCHAR(MAX) NULL, -- 55
    [AIToolInterested in Using]             NVARCHAR(MAX) NULL, -- 56
    [AIToolCurrently Using]                 NVARCHAR(MAX) NULL, -- 57
    [AIToolNot interested in Using]         NVARCHAR(MAX) NULL, -- 58
    [AINextVery different]                  NVARCHAR(MAX) NULL, -- 59
    [AINextNeither different nor similar]   NVARCHAR(MAX) NULL, -- 60
    [AINextSomewhat similar]                NVARCHAR(MAX) NULL, -- 61
    [AINextVery similar]                    NVARCHAR(MAX) NULL, -- 62
    [AINextSomewhat different]              NVARCHAR(MAX) NULL, -- 63
    TBranch                                 NVARCHAR(MAX) NULL, -- 64
    ICorPM                                  NVARCHAR(MAX) NULL, -- 65
    WorkExp                                 NVARCHAR(MAX) NULL, -- 66
    Knowledge_1                             NVARCHAR(MAX) NULL, -- 67
    Knowledge_2                             NVARCHAR(MAX) NULL, -- 68
    Knowledge_3                             NVARCHAR(MAX) NULL, -- 69
    Knowledge_4                             NVARCHAR(MAX) NULL, -- 70
    Knowledge_5                             NVARCHAR(MAX) NULL, -- 71
    Knowledge_6                             NVARCHAR(MAX) NULL, -- 72
    Knowledge_7                             NVARCHAR(MAX) NULL, -- 73
    Knowledge_8                             NVARCHAR(MAX) NULL, -- 74
    Frequency_1                             NVARCHAR(MAX) NULL, -- 75
    Frequency_2                             NVARCHAR(MAX) NULL, -- 76
    Frequency_3                             NVARCHAR(MAX) NULL, -- 77
    TimeSearching                           NVARCHAR(MAX) NULL, -- 78
    TimeAnswering                           NVARCHAR(MAX) NULL, -- 79
    ProfessionalTech                        NVARCHAR(MAX) NULL, -- 80
    Industry                                NVARCHAR(MAX) NULL, -- 81
    SurveyLength                            NVARCHAR(MAX) NULL, -- 82
    SurveyEase                              NVARCHAR(MAX) NULL, -- 83
    ConvertedCompYearly                     NVARCHAR(MAX) NULL  -- 84
);

-- ============================================================================
-- 6. STG : Stack Overflow 2024 (114 colonnes exactes du CSV)
-- ============================================================================
DROP TABLE IF EXISTS stg.so_2024;
CREATE TABLE stg.so_2024 (
    ResponseId                              NVARCHAR(MAX) NULL, -- 1
    MainBranch                              NVARCHAR(MAX) NULL, -- 2
    Age                                     NVARCHAR(MAX) NULL, -- 3
    Employment                              NVARCHAR(MAX) NULL, -- 4
    RemoteWork                              NVARCHAR(MAX) NULL, -- 5
    [Check]                                 NVARCHAR(MAX) NULL, -- 6
    CodingActivities                        NVARCHAR(MAX) NULL, -- 7
    EdLevel                                 NVARCHAR(MAX) NULL, -- 8
    LearnCode                               NVARCHAR(MAX) NULL, -- 9
    LearnCodeOnline                         NVARCHAR(MAX) NULL, -- 10
    TechDoc                                 NVARCHAR(MAX) NULL, -- 11
    YearsCode                               NVARCHAR(MAX) NULL, -- 12
    YearsCodePro                            NVARCHAR(MAX) NULL, -- 13
    DevType                                 NVARCHAR(MAX) NULL, -- 14
    OrgSize                                 NVARCHAR(MAX) NULL, -- 15
    PurchaseInfluence                       NVARCHAR(MAX) NULL, -- 16
    BuyNewTool                              NVARCHAR(MAX) NULL, -- 17
    BuildvsBuy                              NVARCHAR(MAX) NULL, -- 18
    TechEndorse                             NVARCHAR(MAX) NULL, -- 19
    Country                                 NVARCHAR(MAX) NULL, -- 20
    Currency                                NVARCHAR(MAX) NULL, -- 21
    CompTotal                               NVARCHAR(MAX) NULL, -- 22
    LanguageHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 23
    LanguageWantToWorkWith                  NVARCHAR(MAX) NULL, -- 24
    LanguageAdmired                         NVARCHAR(MAX) NULL, -- 25
    DatabaseHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 26
    DatabaseWantToWorkWith                  NVARCHAR(MAX) NULL, -- 27
    DatabaseAdmired                         NVARCHAR(MAX) NULL, -- 28
    PlatformHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 29
    PlatformWantToWorkWith                  NVARCHAR(MAX) NULL, -- 30
    PlatformAdmired                         NVARCHAR(MAX) NULL, -- 31
    WebframeHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 32
    WebframeWantToWorkWith                  NVARCHAR(MAX) NULL, -- 33
    WebframeAdmired                         NVARCHAR(MAX) NULL, -- 34
    EmbeddedHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 35
    EmbeddedWantToWorkWith                  NVARCHAR(MAX) NULL, -- 36
    EmbeddedAdmired                         NVARCHAR(MAX) NULL, -- 37
    MiscTechHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 38
    MiscTechWantToWorkWith                  NVARCHAR(MAX) NULL, -- 39
    MiscTechAdmired                         NVARCHAR(MAX) NULL, -- 40
    ToolsTechHaveWorkedWith                 NVARCHAR(MAX) NULL, -- 41
    ToolsTechWantToWorkWith                 NVARCHAR(MAX) NULL, -- 42
    ToolsTechAdmired                        NVARCHAR(MAX) NULL, -- 43
    NEWCollabToolsHaveWorkedWith            NVARCHAR(MAX) NULL, -- 44
    NEWCollabToolsWantToWorkWith            NVARCHAR(MAX) NULL, -- 45
    NEWCollabToolsAdmired                   NVARCHAR(MAX) NULL, -- 46
    [OpSysPersonal use]                     NVARCHAR(MAX) NULL, -- 47
    [OpSysProfessional use]                 NVARCHAR(MAX) NULL, -- 48
    OfficeStackAsyncHaveWorkedWith          NVARCHAR(MAX) NULL, -- 49
    OfficeStackAsyncWantToWorkWith          NVARCHAR(MAX) NULL, -- 50
    OfficeStackAsyncAdmired                 NVARCHAR(MAX) NULL, -- 51
    OfficeStackSyncHaveWorkedWith           NVARCHAR(MAX) NULL, -- 52
    OfficeStackSyncWantToWorkWith           NVARCHAR(MAX) NULL, -- 53
    OfficeStackSyncAdmired                  NVARCHAR(MAX) NULL, -- 54
    AISearchDevHaveWorkedWith               NVARCHAR(MAX) NULL, -- 55
    AISearchDevWantToWorkWith               NVARCHAR(MAX) NULL, -- 56
    AISearchDevAdmired                      NVARCHAR(MAX) NULL, -- 57
    NEWSOSites                              NVARCHAR(MAX) NULL, -- 58
    SOVisitFreq                             NVARCHAR(MAX) NULL, -- 59
    SOAccount                               NVARCHAR(MAX) NULL, -- 60
    SOPartFreq                              NVARCHAR(MAX) NULL, -- 61
    SOHow                                   NVARCHAR(MAX) NULL, -- 62
    SOComm                                  NVARCHAR(MAX) NULL, -- 63
    AISelect                                NVARCHAR(MAX) NULL, -- 64
    AISent                                  NVARCHAR(MAX) NULL, -- 65
    AIBen                                   NVARCHAR(MAX) NULL, -- 66
    AIAcc                                   NVARCHAR(MAX) NULL, -- 67
    AIComplex                               NVARCHAR(MAX) NULL, -- 68
    [AIToolCurrently Using]                 NVARCHAR(MAX) NULL, -- 69
    [AIToolInterested in Using]             NVARCHAR(MAX) NULL, -- 70
    [AIToolNot interested in Using]         NVARCHAR(MAX) NULL, -- 71
    [AINextMuch more integrated]            NVARCHAR(MAX) NULL, -- 72
    [AINextNo change]                       NVARCHAR(MAX) NULL, -- 73
    [AINextMore integrated]                 NVARCHAR(MAX) NULL, -- 74
    [AINextLess integrated]                 NVARCHAR(MAX) NULL, -- 75
    [AINextMuch less integrated]            NVARCHAR(MAX) NULL, -- 76
    AIThreat                                NVARCHAR(MAX) NULL, -- 77
    AIEthics                                NVARCHAR(MAX) NULL, -- 78
    AIChallenges                            NVARCHAR(MAX) NULL, -- 79
    TBranch                                 NVARCHAR(MAX) NULL, -- 80
    ICorPM                                  NVARCHAR(MAX) NULL, -- 81
    WorkExp                                 NVARCHAR(MAX) NULL, -- 82
    Knowledge_1                             NVARCHAR(MAX) NULL, -- 83
    Knowledge_2                             NVARCHAR(MAX) NULL, -- 84
    Knowledge_3                             NVARCHAR(MAX) NULL, -- 85
    Knowledge_4                             NVARCHAR(MAX) NULL, -- 86
    Knowledge_5                             NVARCHAR(MAX) NULL, -- 87
    Knowledge_6                             NVARCHAR(MAX) NULL, -- 88
    Knowledge_7                             NVARCHAR(MAX) NULL, -- 89
    Knowledge_8                             NVARCHAR(MAX) NULL, -- 90
    Knowledge_9                             NVARCHAR(MAX) NULL, -- 91
    Frequency_1                             NVARCHAR(MAX) NULL, -- 92
    Frequency_2                             NVARCHAR(MAX) NULL, -- 93
    Frequency_3                             NVARCHAR(MAX) NULL, -- 94
    TimeSearching                           NVARCHAR(MAX) NULL, -- 95
    TimeAnswering                           NVARCHAR(MAX) NULL, -- 96
    Frustration                             NVARCHAR(MAX) NULL, -- 97
    ProfessionalTech                        NVARCHAR(MAX) NULL, -- 98
    ProfessionalCloud                       NVARCHAR(MAX) NULL, -- 99
    ProfessionalQuestion                    NVARCHAR(MAX) NULL, -- 100
    Industry                                NVARCHAR(MAX) NULL, -- 101
    JobSatPoints_1                          NVARCHAR(MAX) NULL, -- 102
    JobSatPoints_4                          NVARCHAR(MAX) NULL, -- 103
    JobSatPoints_5                          NVARCHAR(MAX) NULL, -- 104
    JobSatPoints_6                          NVARCHAR(MAX) NULL, -- 105
    JobSatPoints_7                          NVARCHAR(MAX) NULL, -- 106
    JobSatPoints_8                          NVARCHAR(MAX) NULL, -- 107
    JobSatPoints_9                          NVARCHAR(MAX) NULL, -- 108
    JobSatPoints_10                         NVARCHAR(MAX) NULL, -- 109
    JobSatPoints_11                         NVARCHAR(MAX) NULL, -- 110
    SurveyLength                            NVARCHAR(MAX) NULL, -- 111
    SurveyEase                              NVARCHAR(MAX) NULL, -- 112
    ConvertedCompYearly                     NVARCHAR(MAX) NULL, -- 113
    JobSat                                  NVARCHAR(MAX) NULL  -- 114
);

-- ============================================================================
-- 7. STG : Stack Overflow 2025 (172 colonnes exactes du CSV)
-- ============================================================================
DROP TABLE IF EXISTS stg.so_2025;
CREATE TABLE stg.so_2025 (
    ResponseId                                  NVARCHAR(MAX) NULL, -- 1
    MainBranch                                  NVARCHAR(MAX) NULL, -- 2
    Age                                         NVARCHAR(MAX) NULL, -- 3
    EdLevel                                     NVARCHAR(MAX) NULL, -- 4
    Employment                                  NVARCHAR(MAX) NULL, -- 5
    EmploymentAddl                              NVARCHAR(MAX) NULL, -- 6
    WorkExp                                     NVARCHAR(MAX) NULL, -- 7
    LearnCodeChoose                             NVARCHAR(MAX) NULL, -- 8
    LearnCode                                   NVARCHAR(MAX) NULL, -- 9
    LearnCodeAI                                 NVARCHAR(MAX) NULL, -- 10
    AILearnHow                                  NVARCHAR(MAX) NULL, -- 11
    YearsCode                                   NVARCHAR(MAX) NULL, -- 12
    DevType                                     NVARCHAR(MAX) NULL, -- 13
    OrgSize                                     NVARCHAR(MAX) NULL, -- 14
    ICorPM                                      NVARCHAR(MAX) NULL, -- 15
    RemoteWork                                  NVARCHAR(MAX) NULL, -- 16
    PurchaseInfluence                           NVARCHAR(MAX) NULL, -- 17
    TechEndorseIntro                            NVARCHAR(MAX) NULL, -- 18
    TechEndorse_1                               NVARCHAR(MAX) NULL, -- 19
    TechEndorse_2                               NVARCHAR(MAX) NULL, -- 20
    TechEndorse_3                               NVARCHAR(MAX) NULL, -- 21
    TechEndorse_4                               NVARCHAR(MAX) NULL, -- 22
    TechEndorse_5                               NVARCHAR(MAX) NULL, -- 23
    TechEndorse_6                               NVARCHAR(MAX) NULL, -- 24
    TechEndorse_7                               NVARCHAR(MAX) NULL, -- 25
    TechEndorse_8                               NVARCHAR(MAX) NULL, -- 26
    TechEndorse_9                               NVARCHAR(MAX) NULL, -- 27
    TechEndorse_13                              NVARCHAR(MAX) NULL, -- 28
    TechEndorse_13_TEXT                         NVARCHAR(MAX) NULL, -- 29
    TechOppose_1                                NVARCHAR(MAX) NULL, -- 30
    TechOppose_2                                NVARCHAR(MAX) NULL, -- 31
    TechOppose_3                                NVARCHAR(MAX) NULL, -- 32
    TechOppose_5                                NVARCHAR(MAX) NULL, -- 33
    TechOppose_7                                NVARCHAR(MAX) NULL, -- 34
    TechOppose_9                                NVARCHAR(MAX) NULL, -- 35
    TechOppose_11                               NVARCHAR(MAX) NULL, -- 36
    TechOppose_13                               NVARCHAR(MAX) NULL, -- 37
    TechOppose_16                               NVARCHAR(MAX) NULL, -- 38
    TechOppose_15                               NVARCHAR(MAX) NULL, -- 39
    TechOppose_15_TEXT                          NVARCHAR(MAX) NULL, -- 40
    Industry                                    NVARCHAR(MAX) NULL, -- 41
    JobSatPoints_1                              NVARCHAR(MAX) NULL, -- 42
    JobSatPoints_2                              NVARCHAR(MAX) NULL, -- 43
    JobSatPoints_3                              NVARCHAR(MAX) NULL, -- 44
    JobSatPoints_4                              NVARCHAR(MAX) NULL, -- 45
    JobSatPoints_5                              NVARCHAR(MAX) NULL, -- 46
    JobSatPoints_6                              NVARCHAR(MAX) NULL, -- 47
    JobSatPoints_7                              NVARCHAR(MAX) NULL, -- 48
    JobSatPoints_8                              NVARCHAR(MAX) NULL, -- 49
    JobSatPoints_9                              NVARCHAR(MAX) NULL, -- 50
    JobSatPoints_10                             NVARCHAR(MAX) NULL, -- 51
    JobSatPoints_11                             NVARCHAR(MAX) NULL, -- 52
    JobSatPoints_13                             NVARCHAR(MAX) NULL, -- 53
    JobSatPoints_14                             NVARCHAR(MAX) NULL, -- 54
    JobSatPoints_15                             NVARCHAR(MAX) NULL, -- 55
    JobSatPoints_16                             NVARCHAR(MAX) NULL, -- 56
    JobSatPoints_15_TEXT                        NVARCHAR(MAX) NULL, -- 57
    AIThreat                                    NVARCHAR(MAX) NULL, -- 58
    NewRole                                     NVARCHAR(MAX) NULL, -- 59
    ToolCountWork                               NVARCHAR(MAX) NULL, -- 60
    ToolCountPersonal                           NVARCHAR(MAX) NULL, -- 61
    Country                                     NVARCHAR(MAX) NULL, -- 62
    Currency                                    NVARCHAR(MAX) NULL, -- 63
    CompTotal                                   NVARCHAR(MAX) NULL, -- 64
    LanguageChoice                              NVARCHAR(MAX) NULL, -- 65
    LanguageHaveWorkedWith                      NVARCHAR(MAX) NULL, -- 66
    LanguageWantToWorkWith                      NVARCHAR(MAX) NULL, -- 67
    LanguageAdmired                             NVARCHAR(MAX) NULL, -- 68
    LanguagesHaveEntry                          NVARCHAR(MAX) NULL, -- 69
    LanguagesWantEntry                          NVARCHAR(MAX) NULL, -- 70
    DatabaseChoice                              NVARCHAR(MAX) NULL, -- 71
    DatabaseHaveWorkedWith                      NVARCHAR(MAX) NULL, -- 72
    DatabaseWantToWorkWith                      NVARCHAR(MAX) NULL, -- 73
    DatabaseAdmired                             NVARCHAR(MAX) NULL, -- 74
    DatabaseHaveEntry                           NVARCHAR(MAX) NULL, -- 75
    DatabaseWantEntry                           NVARCHAR(MAX) NULL, -- 76
    PlatformChoice                              NVARCHAR(MAX) NULL, -- 77
    PlatformHaveWorkedWith                      NVARCHAR(MAX) NULL, -- 78
    PlatformWantToWorkWith                      NVARCHAR(MAX) NULL, -- 79
    PlatformAdmired                             NVARCHAR(MAX) NULL, -- 80
    PlatformHaveEntry                           NVARCHAR(MAX) NULL, -- 81
    PlatformWantEntry                           NVARCHAR(MAX) NULL, -- 82
    WebframeChoice                              NVARCHAR(MAX) NULL, -- 83
    WebframeHaveWorkedWith                      NVARCHAR(MAX) NULL, -- 84
    WebframeWantToWorkWith                      NVARCHAR(MAX) NULL, -- 85
    WebframeAdmired                             NVARCHAR(MAX) NULL, -- 86
    WebframeHaveEntry                           NVARCHAR(MAX) NULL, -- 87
    WebframeWantEntry                           NVARCHAR(MAX) NULL, -- 88
    DevEnvsChoice                               NVARCHAR(MAX) NULL, -- 89
    DevEnvsHaveWorkedWith                       NVARCHAR(MAX) NULL, -- 90
    DevEnvsWantToWorkWith                       NVARCHAR(MAX) NULL, -- 91
    DevEnvsAdmired                              NVARCHAR(MAX) NULL, -- 92
    DevEnvHaveEntry                             NVARCHAR(MAX) NULL, -- 93
    DevEnvWantEntry                             NVARCHAR(MAX) NULL, -- 94
    SOTagsHaveWorkedWith                        NVARCHAR(MAX) NULL, -- 95
    SOTagsWantToWorkWith                        NVARCHAR(MAX) NULL, -- 96
    SOTagsAdmired                               NVARCHAR(MAX) NULL, -- 97
    SOTagsHaveEntry                             NVARCHAR(MAX) NULL, -- 98
    [SOTagsWant Entry]                          NVARCHAR(MAX) NULL, -- 99
    [OpSysPersonal use]                         NVARCHAR(MAX) NULL, -- 100
    [OpSysProfessional use]                     NVARCHAR(MAX) NULL, -- 101
    OfficeStackAsyncHaveWorkedWith              NVARCHAR(MAX) NULL, -- 102
    OfficeStackAsyncWantToWorkWith              NVARCHAR(MAX) NULL, -- 103
    OfficeStackAsyncAdmired                     NVARCHAR(MAX) NULL, -- 104
    OfficeStackHaveEntry                        NVARCHAR(MAX) NULL, -- 105
    OfficeStackWantEntry                        NVARCHAR(MAX) NULL, -- 106
    CommPlatformHaveWorkedWith                  NVARCHAR(MAX) NULL, -- 107
    CommPlatformWantToWorkWith                  NVARCHAR(MAX) NULL, -- 108
    CommPlatformAdmired                         NVARCHAR(MAX) NULL, -- 109
    CommPlatformHaveEntr                        NVARCHAR(MAX) NULL, -- 110
    CommPlatformWantEntr                        NVARCHAR(MAX) NULL, -- 111
    AIModelsChoice                              NVARCHAR(MAX) NULL, -- 112
    AIModelsHaveWorkedWith                      NVARCHAR(MAX) NULL, -- 113
    AIModelsWantToWorkWith                      NVARCHAR(MAX) NULL, -- 114
    AIModelsAdmired                             NVARCHAR(MAX) NULL, -- 115
    AIModelsHaveEntry                           NVARCHAR(MAX) NULL, -- 116
    AIModelsWantEntry                           NVARCHAR(MAX) NULL, -- 117
    SOAccount                                   NVARCHAR(MAX) NULL, -- 118
    SOVisitFreq                                 NVARCHAR(MAX) NULL, -- 119
    SODuration                                  NVARCHAR(MAX) NULL, -- 120
    SOPartFreq                                  NVARCHAR(MAX) NULL, -- 121
    SO_Dev_Content                              NVARCHAR(MAX) NULL, -- 122
    SO_Actions_1                                NVARCHAR(MAX) NULL, -- 123
    SO_Actions_16                               NVARCHAR(MAX) NULL, -- 124
    SO_Actions_3                                NVARCHAR(MAX) NULL, -- 125
    SO_Actions_4                                NVARCHAR(MAX) NULL, -- 126
    SO_Actions_5                                NVARCHAR(MAX) NULL, -- 127
    SO_Actions_6                                NVARCHAR(MAX) NULL, -- 128
    SO_Actions_9                                NVARCHAR(MAX) NULL, -- 129
    SO_Actions_7                                NVARCHAR(MAX) NULL, -- 130
    SO_Actions_10                               NVARCHAR(MAX) NULL, -- 131
    SO_Actions_15                               NVARCHAR(MAX) NULL, -- 132
    SO_Actions_15_TEXT                          NVARCHAR(MAX) NULL, -- 133
    SOComm                                      NVARCHAR(MAX) NULL, -- 134
    SOFriction                                  NVARCHAR(MAX) NULL, -- 135
    AISelect                                    NVARCHAR(MAX) NULL, -- 136
    AISent                                      NVARCHAR(MAX) NULL, -- 137
    AIAcc                                       NVARCHAR(MAX) NULL, -- 138
    AIComplex                                   NVARCHAR(MAX) NULL, -- 139
    [AIToolCurrently partially AI]              NVARCHAR(MAX) NULL, -- 140
    [AIToolDon't plan to use AI for this task]  NVARCHAR(MAX) NULL, -- 141
    [AIToolPlan to partially use AI]            NVARCHAR(MAX) NULL, -- 142
    [AIToolPlan to mostly use AI]               NVARCHAR(MAX) NULL, -- 143
    [AIToolCurrently mostly AI]                 NVARCHAR(MAX) NULL, -- 144
    AIFrustration                               NVARCHAR(MAX) NULL, -- 145
    AIExplain                                   NVARCHAR(MAX) NULL, -- 146
    AIAgents                                    NVARCHAR(MAX) NULL, -- 147
    AIAgentChange                               NVARCHAR(MAX) NULL, -- 148
    AIAgent_Uses                                NVARCHAR(MAX) NULL, -- 149
    AgentUsesGeneral                            NVARCHAR(MAX) NULL, -- 150
    [AIAgentImpactSomewhat agree]               NVARCHAR(MAX) NULL, -- 151
    [AIAgentImpactNeutral]                      NVARCHAR(MAX) NULL, -- 152
    [AIAgentImpactSomewhat disagree]            NVARCHAR(MAX) NULL, -- 153
    [AIAgentImpactStrongly agree]               NVARCHAR(MAX) NULL, -- 154
    [AIAgentImpactStrongly disagree]            NVARCHAR(MAX) NULL, -- 155
    [AIAgentChallengesNeutral]                  NVARCHAR(MAX) NULL, -- 156
    [AIAgentChallengesSomewhat disagree]        NVARCHAR(MAX) NULL, -- 157
    [AIAgentChallengesStrongly agree]           NVARCHAR(MAX) NULL, -- 158
    [AIAgentChallengesSomewhat agree]           NVARCHAR(MAX) NULL, -- 159
    [AIAgentChallengesStrongly disagree]        NVARCHAR(MAX) NULL, -- 160
    AIAgentKnowledge                            NVARCHAR(MAX) NULL, -- 161
    AIAgentKnowWrite                            NVARCHAR(MAX) NULL, -- 162
    AIAgentOrchestration                        NVARCHAR(MAX) NULL, -- 163
    AIAgentOrchWrite                            NVARCHAR(MAX) NULL, -- 164
    AIAgentObserveSecure                        NVARCHAR(MAX) NULL, -- 165
    AIAgentObsWrite                             NVARCHAR(MAX) NULL, -- 166
    AIAgentExternal                             NVARCHAR(MAX) NULL, -- 167
    AIAgentExtWrite                             NVARCHAR(MAX) NULL, -- 168
    AIHuman                                     NVARCHAR(MAX) NULL, -- 169
    AIOpen                                      NVARCHAR(MAX) NULL, -- 170
    ConvertedCompYearly                         NVARCHAR(MAX) NULL, -- 171
    JobSat                                      NVARCHAR(MAX) NULL  -- 172
);
GO

-- ============================================================================
-- 8. Controle immediat : schemas et nombre de colonnes par table
-- ============================================================================
SELECT
    s.name             AS schema_name,
    t.name             AS table_name,
    COUNT(c.column_id) AS nb_colonnes
FROM sys.tables AS t
INNER JOIN sys.schemas AS s ON s.schema_id = t.schema_id
INNER JOIN sys.columns AS c ON c.object_id = t.object_id
WHERE s.name IN (N'stg', N'ods', N'dw', N'sec')
GROUP BY s.name, t.name
ORDER BY s.name, t.name;
GO