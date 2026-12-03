/* CAP2761C FINAL PROJECT: Salaries for Top American College Graduates
Team: Tevin-Junior Williams, Tommy, Adriana Gomez
Run against the populated project Azure SQL database in a GO-aware client.
This analysis script does not drop or reload data tables.
12 analytical query sections, followed by a view and stored procedure.
Integration draft: verify against Azure before submission.
*/
SELECT DB_NAME() AS CurrentDatabase;
SELECT COUNT(*) AS CollegesLoaded FROM dbo.College;
GO
-- =========================================================
-- QUERY 1 - SALARY BY FORBES RANK RANGE
-- OWNER: Tevin-Junior
-- RESEARCH QUESTION:
-- How do median alumni salaries compare across Forbes rank ranges?
-- SKILLS: JOIN, CASE, GROUP BY, AVG, COUNT, DENSE_RANK window function
-- =========================================================

SELECT
    CASE
        WHEN r.ForbesRank <= 50 THEN 'Top 50'
        WHEN r.ForbesRank <= 100 THEN '51-100'
        WHEN r.ForbesRank <= 200 THEN '101-200'
        WHEN r.ForbesRank <= 300 THEN '201-300'
        WHEN r.ForbesRank <= 400 THEN '301-400'
        ELSE '401-498'
    END AS RankRange,
    COUNT(*) AS CollegeCount,
    ROUND(AVG(s.MedianAlumniSalary), 2) AS AverageSalary,
    DENSE_RANK() OVER (ORDER BY AVG(s.MedianAlumniSalary) DESC) AS SalaryGroupRank
FROM dbo.Ranking AS r
INNER JOIN dbo.SalaryOutcome AS s
    ON r.CollegeID = s.CollegeID
WHERE s.MedianAlumniSalary IS NOT NULL
GROUP BY
    CASE
        WHEN r.ForbesRank <= 50 THEN 'Top 50'
        WHEN r.ForbesRank <= 100 THEN '51-100'
        WHEN r.ForbesRank <= 200 THEN '101-200'
        WHEN r.ForbesRank <= 300 THEN '201-300'
        WHEN r.ForbesRank <= 400 THEN '301-400'
        ELSE '401-498'
    END
ORDER BY MIN(r.ForbesRank);


-- =========================================================
-- QUERY 2 - TOP 100 COLLEGES BELOW THE OVERALL AVERAGE SALARY
-- OWNER: Tevin-Junior
-- RESEARCH QUESTION:
-- Which highly ranked colleges have salaries below the overall
-- average alumni salary?
-- SKILLS: VARIABLES, AVG, JOIN, FILTERING
-- =========================================================

DECLARE @OverallAverageSalary DECIMAL(12,2);

SELECT @OverallAverageSalary = AVG(MedianAlumniSalary)
FROM dbo.SalaryOutcome
WHERE MedianAlumniSalary IS NOT NULL;

SELECT
    r.ForbesRank,
    c.CollegeName,
    s.MedianAlumniSalary,
    @OverallAverageSalary AS OverallAverageSalary
FROM dbo.College AS c
INNER JOIN dbo.Ranking AS r
    ON c.CollegeID = r.CollegeID
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID = s.CollegeID
WHERE r.ForbesRank <= 100
  AND s.MedianAlumniSalary IS NOT NULL
  AND s.MedianAlumniSalary < @OverallAverageSalary
ORDER BY r.ForbesRank;


-- =========================================================
-- QUERY 3 - COLLEGES ABOVE THEIR REGIONAL AVERAGE
-- OWNER: Tevin-Junior
-- RESEARCH QUESTION:
-- Which colleges outperform the average alumni salary
-- of their own region?
-- SKILLS: CTE, JOIN, GROUP BY, AVG
-- =========================================================

WITH RegionAverage AS
(
    SELECT
        c.RegionID,
        AVG(s.MedianAlumniSalary) AS RegionAverageSalary
    FROM dbo.College AS c
    INNER JOIN dbo.SalaryOutcome AS s
        ON c.CollegeID = s.CollegeID
    WHERE c.RegionID IS NOT NULL
      AND s.MedianAlumniSalary IS NOT NULL
    GROUP BY c.RegionID
)
SELECT
    c.CollegeName,
    rg.RegionName,
    s.MedianAlumniSalary,
    ROUND(ra.RegionAverageSalary, 2) AS RegionAverageSalary,
    r.ForbesRank
FROM dbo.College AS c
INNER JOIN dbo.Region AS rg
    ON c.RegionID = rg.RegionID
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID = s.CollegeID
INNER JOIN dbo.Ranking AS r
    ON c.CollegeID = r.CollegeID
INNER JOIN RegionAverage AS ra
    ON c.RegionID = ra.RegionID
WHERE s.MedianAlumniSalary > ra.RegionAverageSalary
ORDER BY rg.RegionName, s.MedianAlumniSalary DESC;


-- =========================================================
-- QUERY 4 - COLLEGE TYPE AMONG THE TOP 100
-- OWNER: Tevin-Junior
-- RESEARCH QUESTION:
-- Among the top 100 ranked schools, which college types
-- have the strongest salary outcomes?
-- SKILLS: JOIN, GROUP BY, HAVING, AVG, COUNT
-- =========================================================

SELECT
    ct.CollegeTypeName,
    COUNT(*) AS CollegeCount,
    ROUND(AVG(s.MedianAlumniSalary), 2) AS AverageSalary
FROM dbo.College AS c
INNER JOIN dbo.CollegeType AS ct
    ON c.CollegeTypeID = ct.CollegeTypeID
INNER JOIN dbo.Ranking AS r
    ON c.CollegeID = r.CollegeID
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID = s.CollegeID
WHERE r.ForbesRank <= 100
  AND s.MedianAlumniSalary IS NOT NULL
GROUP BY ct.CollegeTypeName
HAVING COUNT(*) >= 10
ORDER BY AverageSalary DESC;

GO
-- TOMMY
-- QUERY 5 - SALARY BY STUDENT-FACULTY RATIO
-- OWNER: Tommy
-- RESEARCH QUESTION:
-- Do colleges with below-average student-faculty ratios have higher median alumni salaries than colleges with above-average student-faculty ratios?
-- SKILLS: SUBQUERY, JOIN, AVG, COUNT, CAST, ROUND
-- =================================================================================================================================================



-- Step 1 - try the inner subquery alone
-- Calculate the overall average student-faculty ratio
SELECT AVG(StudentFacultyRatio) AS OverallAverageRatio
FROM dbo.Enrollment;



-- Group 1: Colleges below the average student-faculty ratio
SELECT
    'Below Average' AS RatioGroup,
    COUNT(*) AS CollegeCount,
    CAST(ROUND(AVG(s.MedianAlumniSalary), 2) AS DECIMAL(12,2)) AS AverageAlumniSalary
FROM dbo.Enrollment AS e
INNER JOIN dbo.SalaryOutcome AS s
    ON e.CollegeID = s.CollegeID
WHERE e.StudentFacultyRatio <
    (SELECT AVG(StudentFacultyRatio)
     FROM dbo.Enrollment)
AND s.MedianAlumniSalary IS NOT NULL;


-- Group 2: Colleges at or above the average student-faculty ratio
SELECT
    'At or Above Average' AS RatioGroup,
    COUNT(*) AS CollegeCount,
    CAST(ROUND(AVG(s.MedianAlumniSalary), 2) AS DECIMAL(12,2)) AS AverageAlumniSalary
FROM dbo.Enrollment AS e
INNER JOIN dbo.SalaryOutcome AS s
    ON e.CollegeID = s.CollegeID
WHERE e.StudentFacultyRatio >=
    (SELECT AVG(StudentFacultyRatio)
     FROM dbo.Enrollment)
AND s.MedianAlumniSalary IS NOT NULL;




-- ==============================================================================
-- QUERY 6 - AVERAGE ALUMNI SALARY BY CAMPUS SETTING
-- OWNER: Tommy
-- RESEARCH QUESTION:
-- Do Urban, Suburban, and Rural colleges differ in average median alumni salary?
-- SKILLS: INNER JOIN, GROUP BY, AVG, COUNT, CAST, ROUND, ORDER BY
-- ==============================================================================

SELECT
    c.CampusSetting,
    COUNT(*) AS CollegeCount,
    CAST(ROUND(AVG(s.MedianAlumniSalary), 2) AS DECIMAL(12,2)) AS AverageAlumniSalary
FROM dbo.College AS c
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID = s.CollegeID
WHERE c.CampusSetting IS NOT NULL
  AND s.MedianAlumniSalary IS NOT NULL
GROUP BY c.CampusSetting
ORDER BY AverageAlumniSalary DESC;



-- ============================================================================================================
-- QUERY 7 - ALUMNI SALARY BY CARNEGIE CLASSIFICATION
-- OWNER: Tommy
-- RESEARCH QUESTION:
-- Do colleges with Very High Research Activity have higher average median alumni salaries than other colleges?
-- SKILLS: CASE, LIKE, INNER JOIN, GROUP BY, AVG, COUNT, CAST, ROUND
-- ============================================================================================================

SELECT
    CASE
        WHEN c.CarnegieClassification LIKE
            '%Very High Research Activity%'
            THEN 'Very High Research Activity'
        WHEN c.CarnegieClassification LIKE
            '%High Research Activity%'
            THEN 'High Research Activity'
        ELSE 'Other Classifications'
    END AS CarnegieGroup,
    COUNT(*) AS CollegeCount,
    CAST(ROUND(AVG(s.MedianAlumniSalary), 2) AS DECIMAL(12,2)) AS AverageAlumniSalary
FROM dbo.College AS c
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID = s.CollegeID
WHERE c.CarnegieClassification IS NOT NULL
  AND s.MedianAlumniSalary IS NOT NULL
GROUP BY
    CASE
        WHEN c.CarnegieClassification LIKE
            '%Very High Research Activity%'
            THEN 'Very High Research Activity'
        WHEN c.CarnegieClassification LIKE
            '%High Research Activity%'
            THEN 'High Research Activity'
        ELSE 'Other Classifications'
    END
ORDER BY AverageAlumniSalary DESC;


-- =====================================================================================================================================================
-- QUERY 8 - ALUMNI SALARY BY SCHOOL SIZE
-- OWNER: Tommy
-- RESEARCH QUESTION:
-- Do large, medium, and small colleges differ in average median alumni salary, and which school sizes have an average salary above the overall average?
-- SKILLS: DECLARE, SELECT ASSIGNMENT, INNER JOIN, GROUP BY, AVG, COUNT, CAST, ROUND, ORDER BY
-- =====================================================================================================================================================

-- Store the average alumni salary across all colleges in a variable
DECLARE @AllCollegesAvgSalary DECIMAL(10,2);

SELECT @AllCollegesAvgSalary = AVG(MedianAlumniSalary)
FROM dbo.SalaryOutcome
WHERE MedianAlumniSalary IS NOT NULL;

-- Compare average alumni salaries by school size against the all colleges average
SELECT
    c.SchoolSize,
    COUNT(*) AS CollegeCount,
    CAST(ROUND(AVG(s.MedianAlumniSalary), 2) AS DECIMAL(12,2)) AS AverageAlumniSalary,
    @AllCollegesAvgSalary AS AllCollegesAvgSalary
FROM dbo.College AS c
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID = s.CollegeID
WHERE c.SchoolSize IS NOT NULL
  AND s.MedianAlumniSalary IS NOT NULL
GROUP BY c.SchoolSize
ORDER BY AverageAlumniSalary DESC;




GO
-- ADRIANA

-- QUERY 9 - Which of the top 10 Forbes-ranked colleges with reported grant aid are public versus private not-for-profit?
-- OWNER: Adriana Gomez

    SELECT TOP 10
    c.CollegeName,
    ct.CollegeTypeName,
    c.state,
    r.RegionName,
    rk.forbesrank,
    s.MedianAlumniSalary AS AlumniSalary,
    fa.TotalGrantAid AS TotalGrantAid,
    fa.PercentReceivingGrants,
    fa.PercentReceivingFinancialAid
FROM dbo.College c
INNER JOIN dbo.FinancialAid fa
ON c.CollegeID = fa.CollegeID
INNER JOIN dbo.CollegeType ct 
ON c.CollegeTypeID = ct.CollegeTypeID
INNER JOIN dbo.Region AS r
ON c.RegionID=r.RegionID
INNER JOIN dbo.Ranking AS rk
ON c.CollegeID=rk.CollegeID
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID=s.CollegeID
WHERE fa.TotalGrantAid IS NOT NULL
ORDER BY rk.ForbesRank ASC, c.CollegeID ASC;

-- QUERY 10 - How do total enrollment and grant aid vary by region and college type among institutions with above-average enrollment?
-- OWNER: Adriana Gomez

DROP TABLE IF EXISTS #Colleges;

SELECT 
   c.CollegeName,
   C.RegionID,
   r.RegionName,
   ct.CollegeTypeName,
   e.StudentPopulation,
   e.UndergraduatePopulation,
    fa.TotalGrantAid,
    fa.PercentReceivingGrants
    INTO #Colleges
  FROM dbo.College c
INNER JOIN dbo.FinancialAid fa 
ON c.CollegeID = fa.CollegeID
INNER JOIN dbo.Enrollment e ON c.CollegeID = e.CollegeID
INNER JOIN dbo.CollegeType ct ON c.CollegeTypeID = ct.CollegeTypeID
INNER JOIN dbo.Region AS r ON c.RegionID=r.RegionID;

--- Detail query

SELECT
    RegionName,
    AVG(CAST(StudentPopulation AS DECIMAL(18,2))) AS AvgStudentPopulation,
    AVG(CAST(UndergraduatePopulation AS DECIMAL(18,2))) AS AvgUndergraduatePopulation,
    CAST(
        AVG(CAST(UndergraduatePopulation AS DECIMAL(18,2))) * 100.0 / NULLIF(AVG(CAST(StudentPopulation AS DECIMAL(18,2))), 0)
        AS DECIMAL(6, 3)
    ) AS PercentageUndergraduatePopulation
FROM #Colleges
WHERE RegionID IS NOT NULL
GROUP BY RegionName;

--- Detail query
SELECT
    RegionName,
    CollegeTypeName,
    SUM(CAST(StudentPopulation AS BIGINT)) AS TotalStudentPopulation,
    SUM(TotalGrantAid) AS TotalGrantAidRegion 
FROM #Colleges
WHERE RegionID IS NOT NULL
  AND StudentPopulation > (
      SELECT AVG(CAST(StudentPopulation AS DECIMAL(18,2)))
      FROM #Colleges
      WHERE RegionID IS NOT NULL
  )
GROUP BY RegionName, CollegeTypeName
ORDER BY RegionName, CollegeTypeName;

DROP TABLE IF EXISTS #Colleges;


-- QUERY 11 - How do average median alumni salaries and total grant aid compare by region and college type?
-- OWNER: Adriana Gomez

-- NULL returns both college types; set to Public or Private not-for-profit to filter.
DECLARE @CollegeTypeName VARCHAR(50) = NULL;

SELECT 
    ct.CollegeTypeName,
    SUM(fa.TotalGrantAid) AS TotalGrant,
    AVG(s.medianalumnisalary) AS AlumniSalaryAverage
FROM dbo.College AS c
INNER JOIN dbo.FinancialAid AS fa 
    ON c.CollegeID = fa.CollegeID
INNER JOIN dbo.CollegeType AS ct 
    ON c.CollegeTypeID = ct.CollegeTypeID
    INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID=s.CollegeID
WHERE (@CollegeTypeName IS NULL OR ct.CollegeTypeName = @CollegeTypeName)
GROUP BY ct.CollegeTypeName;

-- Regional breakdown by college type
SELECT
    c.RegionID,
    r.RegionName,
    ct.CollegeTypeName,
    SUM(fa.TotalGrantAid) AS TotalGrant,
    AVG(s.medianalumnisalary) AS AlumniSalaryAverage,
    CAST(ROUND(AVG(fa.PercentReceivingFinancialAid),2) AS DECIMAL (5,2)) AS PercentageFinancialAid
FROM dbo.College AS c
INNER JOIN dbo.FinancialAid AS fa 
    ON c.CollegeID = fa.CollegeID
INNER JOIN dbo.CollegeType AS ct 
    ON c.CollegeTypeID = ct.CollegeTypeID
     INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID=s.CollegeID
    INNER JOIN dbo.Region AS r ON c.RegionID=r.RegionID
WHERE (@CollegeTypeName IS NULL OR ct.CollegeTypeName = @CollegeTypeName) AND c.regionID IS NOT NULL
GROUP BY 
    c.RegionID,
    r.Regionname,
    ct.CollegeTypeName
ORDER BY 
    AVG(s.medianalumnisalary) DESC;

-- QUERY 12 - Which California public urban colleges award the most grant aid, and which states or territories have the highest average median alumni salary among public colleges?
-- OWNER: Adriana Gomez
-- Set @StateCode to CA for California detail, or another code for the top 10 state/territory summary.
-- The ELSE branch intentionally includes California and all other states/territories with known regions.

  GO
   DECLARE @CollegeTypeName VARCHAR(50) = 'Public';
   DECLARE @StateCode VARCHAR (50) = 'CA';
   DECLARE @CampusSetting VARCHAR (50) = 'Urban';
IF @StateCode='CA'
BEGIN
    SELECT TOP 10
    c.CollegeName,
    c.StateCode,
    c.RegionID,
    r.RegionName,
    c.CampusSetting,
    ct.CollegeTypeName,
    s.medianalumnisalary,
   fa.TotalGrantAid,
   e.StudentPopulation,
   fa.PercentReceivingFinancialAid
FROM dbo.College c
INNER JOIN dbo.FinancialAid fa
ON c.CollegeID = fa.CollegeID
INNER JOIN dbo.CollegeType ct ON c.CollegeTypeID = ct.CollegeTypeID
INNER JOIN dbo.Enrollment e ON c.CollegeID = e.CollegeID
INNER JOIN dbo.Region AS r ON c.RegionID=r.RegionID
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID=s.CollegeID
WHERE c.StateCode = @StateCode
      AND ct.CollegeTypeName = @CollegeTypeName
      AND c.CampusSetting=@CampusSetting
     ORDER BY fa.TotalGrantAid DESC, c.CollegeID ASC;
END
ELSE 
BEGIN
SELECT TOP 10 
    c.StateCode,
    r.RegionName,
    ct.CollegeTypeName,
   SUM(fa.TotalGrantAid) AS TotalGrantAid,
   CAST(AVG(s.medianalumnisalary) AS DECIMAL (12,2)) AS AlumniSalaryAverage,
   MAX(e.StudentPopulation) AS MaxStudentPopulation
FROM dbo.College c
INNER JOIN dbo.FinancialAid fa
ON c.CollegeID = fa.CollegeID
INNER JOIN dbo.CollegeType ct ON c.CollegeTypeID = ct.CollegeTypeID
INNER JOIN dbo.Enrollment e ON c.CollegeID = e.CollegeID
INNER JOIN dbo.Region AS r ON c.RegionID=r.RegionID
INNER JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID=s.CollegeID
WHERE c.RegionID IS NOT NULL
AND ct.CollegeTypeName=@CollegeTypeName
GROUP BY r.RegionName,c.StateCode,ct.CollegeTypeName
ORDER BY AVG(s.medianalumnisalary) DESC, c.StateCode ASC;
END



GO
-- TOMMY VIEW
-- VIEW - COLLEGE SALARY ANALYSIS
-- OWNER: Tommy
-- PURPOSE:
-- Create a combined dataset containing college information, ranking, region, college type, enrollment details, and median alumni salary.
-- This view supports analysis of Forbes rank, student-faculty ratio, campus setting, Carnegie classification, and school size.
-- SKILLS: DROP VIEW IF EXISTS, CREATE VIEW, LEFT JOIN, GO
-- ======================================================================================================================================

GO

DROP VIEW IF EXISTS dbo.vw_CollegeSalaryAnalysis;

GO

CREATE VIEW dbo.vw_CollegeSalaryAnalysis AS
SELECT
    c.CollegeID,
    c.CollegeName,
    c.City,
    c.State,
    rg.RegionName,
    ct.CollegeTypeName,
    r.ForbesRank,
    c.CampusSetting,
    c.SchoolSize,
    c.YearFounded,
    c.CarnegieClassification,
    e.StudentPopulation,
    e.TotalStudentPopulation,
    e.UndergraduatePopulation,
    e.StudentFacultyRatio,
    s.MedianAlumniSalary
FROM dbo.College AS c
LEFT JOIN dbo.Region AS rg
    ON c.RegionID = rg.RegionID
LEFT JOIN dbo.CollegeType AS ct
    ON c.CollegeTypeID = ct.CollegeTypeID
LEFT JOIN dbo.Ranking AS r
    ON c.CollegeID = r.CollegeID
LEFT JOIN dbo.Enrollment AS e
    ON c.CollegeID = e.CollegeID
LEFT JOIN dbo.SalaryOutcome AS s
    ON c.CollegeID = s.CollegeID;

GO

-- Test the view
SELECT *
FROM dbo.vw_CollegeSalaryAnalysis;


GO
-- SHARED STORED PROCEDURE
/*
STORED PROCEDURE CONTRIBUTION - TEVIN-JUNIOR
Shared project requirement: Stored Procedure with IF/ELSE

Purpose:
Return colleges within a chosen Forbes rank cutoff.
The @AboveAverage parameter determines whether the procedure
returns colleges at/above the overall average salary or below it.

@AboveAverage = 1  -> at or above overall average
@AboveAverage = 0  -> below overall average
*/

DROP PROCEDURE IF EXISTS dbo.GetCollegesBySalaryPerformance;
GO

CREATE PROCEDURE dbo.GetCollegesBySalaryPerformance
    @RankCutoff INT,
    @AboveAverage BIT
AS
BEGIN
    DECLARE @AverageSalary DECIMAL(12,2);

    SELECT @AverageSalary = AVG(MedianAlumniSalary)
    FROM dbo.SalaryOutcome
    WHERE MedianAlumniSalary IS NOT NULL;

    IF @AboveAverage = 1
    BEGIN
        SELECT
            r.ForbesRank,
            c.CollegeName,
            s.MedianAlumniSalary,
            @AverageSalary AS OverallAverageSalary
        FROM dbo.College AS c
        INNER JOIN dbo.Ranking AS r
            ON c.CollegeID = r.CollegeID
        INNER JOIN dbo.SalaryOutcome AS s
            ON c.CollegeID = s.CollegeID
        WHERE r.ForbesRank <= @RankCutoff
          AND s.MedianAlumniSalary >= @AverageSalary
        ORDER BY r.ForbesRank;
    END
    ELSE
    BEGIN
        SELECT
            r.ForbesRank,
            c.CollegeName,
            s.MedianAlumniSalary,
            @AverageSalary AS OverallAverageSalary
        FROM dbo.College AS c
        INNER JOIN dbo.Ranking AS r
            ON c.CollegeID = r.CollegeID
        INNER JOIN dbo.SalaryOutcome AS s
            ON c.CollegeID = s.CollegeID
        WHERE r.ForbesRank <= @RankCutoff
          AND s.MedianAlumniSalary < @AverageSalary
        ORDER BY r.ForbesRank;
    END
END;
GO

-- Test examples:
EXEC dbo.GetCollegesBySalaryPerformance
    @RankCutoff = 100,
    @AboveAverage = 1;

EXEC dbo.GetCollegesBySalaryPerformance
    @RankCutoff = 100,
    @AboveAverage = 0;

