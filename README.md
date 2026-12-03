# &nbsp;Salaries for Top American College Graduates

CAP2761C – Intermediate Analytics \| Tevin-Junior Williams, Tommy Martinez, and Adriana Gomez

## Database and Source

Top American Colleges 2022 (Kaggle). The database was built from the cleaned export used in a prior Intro to Data Analytics project.

- [Top American Colleges 2022 — Kaggle dataset](https://www.kaggle.com/datasets/kabhishm/top-american-colleges-2022).  
- [Database creation and loading script](https://github.com/tjcbar/cap2761c-final-project/blob/77c8fce6899539065076b13c4d2d6b549eba438a/Database%20File/Build_And_Load_Database.sql)

---

## Overview

This project uses T-SQL to investigate whether attending a highly ranked college is associated with higher alumni salaries and to explore other institutional characteristics related to earnings.

## Brief Description

The relational database includes 498 colleges and 2,496 rows across seven tables: College, Ranking, SalaryOutcome, Enrollment, FinancialAid, Region, and CollegeType. Seven colleges lack salary data and nine lack region data. Missing values were retained rather than imputed. Salary comparisons use the average of institution-level median alumni salaries, not an individual graduate-level average.

## Objectives

- Compare salary outcomes across Forbes ranking ranges and identify exceptions among highly ranked colleges.  
- Examine salary differences by region, institution type, campus setting, student-faculty ratio, research classification and school size.  
- Explore grant aid, enrollment and salary outcomes across institutions and regions.  
- Create reusable SQL objects for further analysis.

## Tools & Technologies

- Azure SQL Database  
- T-SQL (SQL Server)  
- Visual Studio Code  
- Microsoft Excel (visualizations)  
- GitHub (project repository)

## Key Analysis & Queries

| Query | Analysis | Contributor |
| :---- | :---- | :---- |
| 1 | Salary by Forbes rank range | Tevin-Junior |
| 2 | Top-100 colleges below the overall salary average | Tevin-Junior |
| 3 | Colleges above their regional salary average | Tevin-Junior |
| 4 | Top-100 salary by college type | Tevin-Junior |
| 5 | Salary by student-faculty ratio | Tommy Martinez |
| 6 | Salary by campus setting | Tommy Martinez |
| 7 | Salary by Carnegie classification | Tommy Martinez |
| 8 | Salary by school size | Tommy Martinez |
| 9 | Top 10 Forbes-ranked colleges with reported grant aid | Adriana |
| 10 | Total enrollment and grant aid among above-average-enrollment colleges | Adriana |
| 11 | Grant aid and salaries by region and college type | Adriana |
| 12 | Top 10 California public urban colleges by grant aid or top 10 states/territories by average public-college salary | Adriana |

The script also includes `dbo.vw_CollegeSalaryAnalysis` and `dbo.GetCollegesBySalaryPerformance`, a stored procedure with IF/ELSE logic.

[Full SQL script](https://github.com/tjcbar/cap2761c-final-project/blob/77c8fce6899539065076b13c4d2d6b549eba438a/SQL/Final_Project_Queries.sql)

## Findings

Colleges ranked in the top 50 had an average institutional median alumni salary of \$143,950, compared with \$103,916.67 for the 401–498 range. Average salaries declined across all six rank groups. The overall average was \$116,382.08 across 491 colleges with reported salaries.

Tommy's analysis found that colleges with below-average student-faculty ratios averaged \$121,258.36 compared with \$109,857.14 for colleges at or above the average. Very High Research Activity colleges averaged \$123,345.67, while small colleges averaged \$119,592.26. Campus setting showed much smaller differences.

Adriana's regional analysis compares financial aid and salaries across college types. Her submitted visualization indicates that private not-for-profit colleges have higher average institutional median salaries than public colleges across the four named regions. The top 10 ranked colleges in her query include eight private nonprofit and two public institutions. The California branch examines ten public urban colleges selected by total grant aid; the alternative branch ranks states and territories by average institutional median salary among public colleges of all campus settings, including California.

## Visualizations

### Salary by student-faculty ratio

![Salary by student-faculty ratio](Visualizations/Tommy_Visualization_Salary_by_StudentFacultyRatio.png) The original chart label “Above Average” represents the at-or-above-average group.

### Salary by Carnegie classification

![Salary by Carnegie classification](Visualizations/Tommy_Visualization_Salary_by_CarnegieClassification.png)

Additional Excel charts: [Tevin](http://Visualizations/Tevin_Project_Visualization.xlsx), [Tommy](http://Visualizations/Tommy_Visualizations.xlsx), [Adriana](http://Visualizations/Adriana%20Gomez%20-%20Visuals.xlsx).

The California chart in the submitted Excel workbook displays salaries for colleges selected by grant aid, not the ten highest salaries. State-level results include public colleges of all campus settings.

## Presentation

[Final project presentation](https://github.com/tjcbar/cap2761c-final-project.git)

## Conclusion

Higher Forbes rankings are associated with higher institutional median alumni salaries in this dataset, but a high ranking does not guarantee higher earnings. Student-faculty ratio, school size, research classification and college type are additional factors worth investigating. The descriptive results do not establish causation or account for differences in majors, location, student backgrounds or labor markets.

## Running the Project

1. Connect to the designated project Azure SQL database in VS Code using a GO-aware SQL client.  
2. Only for a new, empty project database, run the build-and-load script. It drops existing data tables and must not be rerun casually on the shared database.  
3. Run the master analysis script. It includes 12 query sections, the view and the stored procedure. Query 12 defaults to California; change its state variable to another code to run its top 10 state/territory public-college summary branch.  
4. Verify results and both branches of the stored procedure and Query 12 before submission.

## Use of Generative AI

Generative AI tools, including ChatGPT (OpenAI), Gemini (Google), and Claude (Anthropic), were used to assist with generating additional database tables and supporting data, advanced data wrangling, data normalization, conversion to Azure SQL format, review and debug queries, summarize results, revise written findings, and technical guidance throughout the project.

The analytical database is based on the cleaned Top American Colleges 2022 dataset. Missing salary and region values were retained as NULL rather than imputed.