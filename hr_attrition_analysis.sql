-- Project: HR Employee Attrition Analysis (simulated dataset)
-- Business problem: Which employee segments lose the most people, so that the retention budget goes where it helps most?
-- Data: hr_attrition_clean.csv (1,460 employees, cleaned in Python), imported with LOAD DATA LOCAL INFILE
-- Attrition rate (%) = leavers / employees * 100. "Unknown" and NULL values are left out of the query they affect.

CREATE DATABASE IF NOT EXISTS hr_attrition_db;

USE hr_attrition_db;

-- Create the table (DROP first, so that the script can be re-run)
DROP TABLE IF EXISTS hr_attrition;

CREATE TABLE hr_attrition (
    EmployeeID              INT PRIMARY KEY,
    Age                     INT NULL,
    Gender                  VARCHAR(10),
    Department              VARCHAR(20),
    JobLevel                VARCHAR(10),
    TenureYears             DECIMAL(4,1) NULL,
    MonthlySalary           INT NULL,
    Overtime                VARCHAR(10),
    JobSatisfaction         INT NULL,
    PerformanceRating       INT NULL,
    YearsSinceLastPromotion INT NULL,
    TrainingHoursLastYear   INT NULL,
    WorkMode                VARCHAR(10),
    Attrition               VARCHAR(3),
    AttritionFlag           TINYINT,
    TenureBand              VARCHAR(15),
    SalaryBand              VARCHAR(10),
    SatisfactionGroup       VARCHAR(10),
    PromotionGapBand        VARCHAR(15)
);

-- Import the CSV (change the path to your own file location)
-- NULLIF turns empty cells into NULL (without it, empty numbers can be stored as 0)
LOAD DATA LOCAL INFILE 'C:/path/to/hr_attrition_clean.csv'
INTO TABLE hr_attrition
FIELDS TERMINATED BY ','
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(EmployeeID, @Age, Gender, Department, JobLevel, @TenureYears, @MonthlySalary,
 Overtime, @JobSatisfaction, @PerformanceRating, @YearsSinceLastPromotion,
 @TrainingHoursLastYear, WorkMode, Attrition, AttritionFlag, TenureBand,
 SalaryBand, SatisfactionGroup, PromotionGapBand)
SET Age                     = NULLIF(@Age, ''),
    TenureYears             = NULLIF(@TenureYears, ''),
    MonthlySalary           = NULLIF(@MonthlySalary, ''),
    JobSatisfaction         = NULLIF(@JobSatisfaction, ''),
    PerformanceRating       = NULLIF(@PerformanceRating, ''),
    YearsSinceLastPromotion = NULLIF(@YearsSinceLastPromotion, ''),
    TrainingHoursLastYear   = NULLIF(@TrainingHoursLastYear, '');
    
-- Check 0: Verify data import
-- Rows, leavers and missing values must match the Python notebook
-- Expected: 1460, 1460, 339, 49, 58, 73, 88, 58, 108, 110
SELECT COUNT(*)                                                   AS total_rows,
       COUNT(DISTINCT EmployeeID)                                 AS unique_ids,
       SUM(AttritionFlag)                                         AS leavers,
       SUM(CASE WHEN Age IS NULL THEN 1 ELSE 0 END)               AS missing_age,
       SUM(CASE WHEN TenureYears IS NULL THEN 1 ELSE 0 END)       AS missing_tenure,
       SUM(CASE WHEN MonthlySalary IS NULL THEN 1 ELSE 0 END)     AS missing_salary,
       SUM(CASE WHEN JobSatisfaction IS NULL THEN 1 ELSE 0 END)   AS missing_satisfaction,
       SUM(CASE WHEN PerformanceRating IS NULL THEN 1 ELSE 0 END) AS missing_rating,
       SUM(CASE WHEN YearsSinceLastPromotion IS NULL THEN 1 ELSE 0 END) AS missing_promotion_gap,
       SUM(CASE WHEN TrainingHoursLastYear IS NULL THEN 1 ELSE 0 END)   AS missing_training
FROM hr_attrition;

-- Check 0b: The last column must have exactly 4 values (no hidden characters from the CSV)
SELECT PromotionGapBand, COUNT(*) AS employees
FROM hr_attrition
GROUP BY PromotionGapBand;

-- Query 1: Overall picture
-- Why: the base rate that every segment is compared with
SELECT COUNT(*)                                      AS employees,
       SUM(AttritionFlag)                            AS leavers,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct
FROM hr_attrition;
-- Finding: 1,460 employees, 339 left, overall attrition is 23.2%

-- Query 2: Department-wise (H1)
-- Why: which department should get retention budget first? Rate and gap against the overall rate (subquery)
SELECT Department,
       COUNT(*)                                      AS employees,
       SUM(AttritionFlag)                            AS leavers,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100
             - (SELECT SUM(AttritionFlag) / COUNT(*) * 100 FROM hr_attrition), 1) AS vs_overall_pts
FROM hr_attrition
WHERE Department <> 'Unknown'
GROUP BY Department
ORDER BY attrition_pct DESC;
-- Finding: Sales is highest (27.0%) but Finance is close (25.0%), so H1 is only partially correct

-- Query 3: Tenure-wise (H2)
-- Why: when in an employee's career is the risk highest? Bands built with CASE WHEN (same bands as Python)
SELECT CASE WHEN TenureYears < 2 THEN 'Under 2 yrs'
            WHEN TenureYears < 5 THEN '2 to 5 yrs'
            ELSE 'Over 5 yrs' END                    AS tenure_band,
       COUNT(*)                                      AS employees,
       SUM(AttritionFlag)                            AS leavers,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct
FROM hr_attrition
WHERE TenureYears IS NOT NULL
GROUP BY tenure_band
ORDER BY MIN(TenureYears);
-- Finding: employees with under 2 years leave the most (39.8%) vs 13.3% after 5 years, H2 is correct

-- Query 4: Overtime-wise (H3)
-- Why: does workload push people out?
SELECT Overtime,
       COUNT(*)                                      AS employees,
       SUM(AttritionFlag)                            AS leavers,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct
FROM hr_attrition
WHERE Overtime <> 'Unknown'
GROUP BY Overtime
ORDER BY Overtime;
-- Finding: overtime employees leave twice as often (35.3% vs 17.4%), H3 is correct

-- Query 5: Salary band-wise (H4)
-- Why: is pay the main reason, so that targeted pay correction makes sense? Bands built with CASE WHEN
SELECT CASE WHEN MonthlySalary < 50000  THEN 'Low'
            WHEN MonthlySalary < 100000 THEN 'Mid'
            ELSE 'High' END                          AS salary_band,
       COUNT(*)                                      AS employees,
       SUM(AttritionFlag)                            AS leavers,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct
FROM hr_attrition
WHERE MonthlySalary IS NOT NULL
GROUP BY salary_band
ORDER BY MIN(MonthlySalary);
-- Finding: Low band (24.5%) is only slightly above High band (20.6%), H4 is incorrect

-- Query 6: Job satisfaction-wise (H5)
-- Why: can the satisfaction survey work as an early-warning signal? Groups built with CASE WHEN
SELECT CASE WHEN JobSatisfaction <= 2 THEN 'Low'
            WHEN JobSatisfaction = 3  THEN 'Medium'
            ELSE 'High' END                          AS satisfaction_group,
       COUNT(*)                                      AS employees,
       SUM(AttritionFlag)                            AS leavers,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct
FROM hr_attrition
WHERE JobSatisfaction IS NOT NULL
GROUP BY satisfaction_group
ORDER BY MIN(JobSatisfaction);
-- Finding: low satisfaction leaves more (28.7%) than high satisfaction (19.1%), H5 is correct

-- Query 7: Promotion gap-wise (H6)
-- Why: do employees who wait long for a promotion leave more? Bands built with CASE WHEN
SELECT CASE WHEN YearsSinceLastPromotion <= 1 THEN '0 to 1 yrs'
            WHEN YearsSinceLastPromotion <= 3 THEN '2 to 3 yrs'
            ELSE '4+ yrs' END                        AS promotion_gap_band,
       COUNT(*)                                      AS employees,
       SUM(AttritionFlag)                            AS leavers,
       ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct
FROM hr_attrition
WHERE YearsSinceLastPromotion IS NOT NULL
GROUP BY promotion_gap_band
ORDER BY MIN(YearsSinceLastPromotion);
-- Finding: 4+ yrs leaves less (15.5%) than 0 to 1 yrs (27.0%), H6 is incorrect (explained by tenure in the Python notebook)

-- Query 8: Departments above the overall rate
-- Why: a short list of departments for the retention budget (subquery in FROM and in WHERE)
SELECT Department, employees, leavers, attrition_pct
FROM (SELECT Department,
             COUNT(*)                                      AS employees,
             SUM(AttritionFlag)                            AS leavers,
             ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1) AS attrition_pct
      FROM hr_attrition
      WHERE Department <> 'Unknown'
      GROUP BY Department) AS dept_rates
WHERE attrition_pct > (SELECT SUM(AttritionFlag) / COUNT(*) * 100 FROM hr_attrition)
ORDER BY attrition_pct DESC;
-- Finding: only Sales (27.0%) and Finance (25.0%) are above the overall 23.2%

-- Query 9: Highest-risk segments, tenure x overtime
-- Why: combine the two strongest drivers (H2, H3) to see where the budget should go first. Groups under 50 employees are left out
SELECT tenure_band, Overtime, employees, leavers, attrition_pct
FROM (SELECT CASE WHEN TenureYears < 2 THEN 'Under 2 yrs'
                  WHEN TenureYears < 5 THEN '2 to 5 yrs'
                  ELSE 'Over 5 yrs' END                      AS tenure_band,
             Overtime,
             COUNT(*)                                        AS employees,
             SUM(AttritionFlag)                              AS leavers,
             ROUND(SUM(AttritionFlag) / COUNT(*) * 100, 1)   AS attrition_pct
      FROM hr_attrition
      WHERE TenureYears IS NOT NULL AND Overtime <> 'Unknown'
      GROUP BY tenure_band, Overtime) AS segments
WHERE employees >= 50
ORDER BY attrition_pct DESC;
-- Finding: under 2 yrs with overtime has 60.7% attrition (65 of 107 employees), the first target for the retention budget



