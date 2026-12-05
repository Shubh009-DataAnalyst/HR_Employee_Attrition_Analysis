# HR Employee Attrition Analysis

**Which employee segments lose the most people, and where should the retention budget go first?**

An end-to-end data analytics project using **Python (Google Colab), MySQL and Power BI**.

> **Note:** The dataset used in this project is **simulated** (generated with the help of an AI assistant to look like real HR data). Results are illustrative and are not real company findings. More on this in the [Limitations](#limitations) section.

![Dashboard](Power%20BI%20Dashboard/Dashboard_screenshot.png)

---

## Table of Contents

1. [Quick Summary](#quick-summary)
2. [Why I Chose This Project](#why-i-chose-this-project)
3. [Business Problem](#business-problem)
4. [Dataset](#dataset)
5. [Tools Used](#tools-used)
6. [Project Workflow](#project-workflow)
7. [Hypotheses](#hypotheses)
8. [Data Cleaning](#data-cleaning)
9. [Exploratory Data Analysis (EDA)](#exploratory-data-analysis-eda)
10. [SQL Analysis](#sql-analysis)
11. [Power BI Dashboard](#power-bi-dashboard)
12. [Analysis Type](#analysis-type)
13. [Key Insights](#key-insights)
14. [Recommendations](#recommendations)
15. [Limitations](#limitations)
16. [Challenges and How I Solved Them](#challenges-and-how-i-solved-them)
17. [Learnings](#learnings)
18. [Repository Structure and How to Run](#repository-structure-and-how-to-run)
19. [Future Improvements](#future-improvements)

---

## Quick Summary

| HR Head's question | Answer from the analysis |
|---|---|
| Which department needs retention budget first? | **Sales** has the highest attrition (27.0%, 98 of 363 employees), but **Finance is close** (25.0%). Department alone is a weak guide. |
| When do employees leave? | Mostly in the **first 2 years**: 39.8% attrition, against 13.3% after 5 years. |
| What pushes people out? | **Overtime** (35.3% vs 17.4% without it) and **low job satisfaction** (28.7% vs 19.1% for high). Salary band and promotion gap did not explain attrition. |
| Where should the budget go first? | **New joiners (under 2 years) who work overtime**: 60.7% attrition (65 of 107), about 19% of all 339 leavers. |

**Overall numbers:** Employees 1,460 | Leavers 339 | Attrition rate 23.2%

---

## Why I Chose This Project

I wanted a second project for a **data analyst fresher role** that covers a different business area from my first one (ad campaigns). I chose employee attrition because:

- Every company has to keep its people, and losing them is costly, so the problem is real and easy to understand.
- It uses all the core analyst tools: data cleaning, EDA, SQL and a dashboard.
- The answer leads to a clear action (where to spend a limited retention budget), which is what analysis is for.
- Some of my hypotheses could fail, which let me practise honest testing and not only chart making.

---

## Business Problem

### How I decided the problem

I did research first. Replacing one employee can cost from half to two times that person's yearly salary, according to [Gallup](https://www.gallup.com/workplace/247391/employee-turnover-costs-200-percent-salary.aspx). Gallup also reports that 52% of employees who left voluntarily said their manager or organisation could have prevented it, so a good part of attrition can be reduced. HR teams usually start with descriptive analysis (what happened) and then diagnostic analysis (why it happened), and they break attrition down by dimensions such as tenure, compensation and performance ([NetSuite](https://www.netsuite.com/portal/resource/articles/human-resources/what-is-hr-analytics.shtml) for the analysis types, [Oracle](https://www.oracle.com/human-capital-management/analytics/) for the dimensions).

Then I compared **three problem options** with a simple 4-question check:

| | A: Where to spend the retention budget | B: Early exit of new employees | C: Overtime policy |
|---|---|---|---|
| Who is facing the problem? | HR Head and Finance | Onboarding team | Operations heads |
| What is the problem? | Attrition is high, but it is not clear which segment needs the money | Hiring money is lost in the first year | The link between workload and exits is unclear |
| Can the data answer it? | Yes (department, tenure, salary, overtime) | Partly (tenure only) | Yes, but only one factor |
| What action will follow? | Money goes to high-risk segments | Onboarding redesign | Overtime cap only |

**I chose Option A.** It is a clear decision (where to spend), and options B and C became part of it (the tenure and overtime hypotheses).

### Problem statement

> A company with **1,460 employees** (simulated) has an attrition rate of **23.2%** (339 employees left in the last 12 months). HR has a limited retention budget. The HR Head wants to know **which employee segments (department, tenure, overtime and others) lose the most people, so that the budget goes where it helps most.**

### Who can use this analysis

| Stakeholder | How they use it |
|---|---|
| HR Head | Decide which retention programs to start and for whom |
| Finance / CFO | Approve the budget and see where the money is at risk |
| Department managers | See the attrition risk of their own team |
| CEO | Check the overall picture (summary only) |

---

## Dataset

- **File:** `Data/hr_attrition_raw.csv` (raw) and `Data/hr_attrition_clean.csv` (cleaned)
- **Type:** Simulated. Each row is **one employee**. `Attrition = Yes` means the employee left in the last 12 months. It is a snapshot, not a time series.
- **Size:** 1,500 raw rows and 14 columns. After cleaning: **1,460 rows and 19 columns**.
- **Coverage:** 5 departments (Sales, IT, Operations, Finance, HR), 3 job levels, 3 work modes

| Column | Meaning |
|---|---|
| EmployeeID, Age, Gender | Basic details |
| Department, JobLevel, WorkMode | Department, Junior / Mid / Senior, Onsite / Hybrid / Remote |
| TenureYears | Years in the company |
| MonthlySalary | Monthly salary in ₹ |
| Overtime | Does the employee work overtime (Yes / No) |
| JobSatisfaction, PerformanceRating | Scores from 1 to 5 |
| YearsSinceLastPromotion, TrainingHoursLastYear | Career growth and training |
| Attrition | Target column: Yes or No (no missing values) |
| AttritionFlag, TenureBand, SalaryBand, SatisfactionGroup, PromotionGapBand | Added during cleaning |

Some columns that research often mentions (commute distance, manager rating, work-life balance score) are **not in the data on purpose**, so some hypotheses could not be tested.

### How the data was made (for transparency)

The dataset was generated by an AI assistant with some patterns built into it. I did not know which of my hypotheses would hold, and I tested them myself. But the assistant knows how the data was built, so the results should still be treated as illustrative.

---

## Tools Used

| Tool | Purpose |
|---|---|
| Python (pandas) in Google Colab | Data cleaning and EDA |
| MySQL (Workbench) | SQL analysis, used to cross-check the Python results |
| Power BI Desktop | Dashboard and visual storytelling |
| Google and an AI assistant | Research, learning HR attrition concepts, and guidance while building |

I wrote and ran the code, built the dashboard, and checked that the numbers match across Python, SQL and Power BI.

---

## Project Workflow

```
Problem -> Research -> Hypotheses -> Raw data -> Cleaning (Python) -> EDA (Python) -> SQL (MySQL) -> Dashboard (Power BI) -> Insights
```

1. Decided the business problem with research and a 4-question check.
2. Listed 15 hypotheses from research and kept only the ones my columns could test.
3. Inspected and cleaned the raw data.
4. Calculated attrition rates and tested each hypothesis in EDA.
5. Repeated the analysis in SQL to cross-check the numbers.
6. Built a one-page Power BI dashboard.
7. Wrote insights and recommendations.

---

## Hypotheses

### How I made them

I collected **15 candidate hypotheses** from research (articles, studies and HR blogs). I kept a hypothesis only if:

1. It is **linked to the business problem** (where to spend the budget).
2. My dataset has the **columns needed** to test it.
3. The result can lead to an **action**.

Six passed. Three of them are **core** (they answer the problem directly: where, when, what). Three are **supporting** (they explain why).

### Hypotheses and results

| # | Hypothesis | Linked to business problem | Result |
|---|---|---|---|
| H1 | Sales has the highest attrition of all departments | Where to spend (core) | **Partially correct.** Sales is highest (27.0%) but Finance is close (25.0%), a gap of only 2.0 points. |
| H2 | Employees with under 2 years of tenure leave the most | When to act (core) | **Correct.** 39.8% vs 13.3% after 5 years. |
| H3 | Employees who work overtime leave more | What to fix (core) | **Correct.** 35.3% vs 17.4%. |
| H4 | Low salary band has higher attrition | Is pay correction needed (supporting) | **Incorrect.** Low band 24.5% vs high band 20.6%, a small gap. |
| H5 | Low job satisfaction has higher attrition | Early-warning signal (supporting) | **Correct.** 28.7% vs 19.1% for high. |
| H6 | A long wait since last promotion has higher attrition | Career growth (supporting) | **Incorrect.** 4+ years without promotion: 15.5% vs 27.0% for 0 to 1 year (opposite direction). |

Not every hypothesis was correct, and that is expected. H4 and H6 were rejected, and H1 was only partly right.

**Why H6 came out opposite:** The 0 to 1 year group contains many new joiners, who leave the most (H2). Inside the same tenure band (over 5 years), the rates are almost equal: 13.4%, 13.4% and 14.6%. So this is a tenure effect, not a promotion effect.

### Research basis

| Hypothesis | What the research suggested |
|---|---|
| H1 | Sales is often among the highest-turnover functions ([Remote](https://remote.com/blog/employee-turnover), [Pave](https://pave.com/blog-posts/employee-turnover-data), [Mercer via NetSuite](https://www.netsuite.com/portal/resource/articles/human-resources/employee-turnover.shtml)) |
| H2 | Exits concentrate in the early years ([JAIEP study](https://jaiep.journals.ekb.eg/article_458957_7557c36201b3e4726260b6b8cba68c92.pdf), [DataCamp workspace](https://www.datacamp.com/datalab/w/fee0c316-71ca-4c4e-bd3e-2cfe2af49928/edit)) |
| H3 | Overtime raised exit risk in the JAIEP study |
| H4 | Pay and promotion are common drivers ([ADP](https://www.adp.com/spark/articles/2018/04/big-data-helps-hr-unlock-robust-employee-retention-strategies.aspx)) |
| H5 | Satisfaction lowered exit risk in the JAIEP study, but another source showed the opposite, so it needed testing |
| H6 | ADP lists promotion as a driver, but the JAIEP study showed the opposite sign, so it needed testing |

### Ideas I did not test

| Idea | Why not tested |
|---|---|
| Age | Not a fair or practical lever for budget; tenure is a better proxy |
| Training hours | Weak link to "where to spend"; training is also a company choice, so cause and effect can mix |
| Work mode | Research is about policy changes (return-to-office), but the data only has the current mode |
| High performers leave more | Department answers "where to spend" more directly (kept as future work) |
| Job level | Overlaps with salary and tenure and leads to the same action |
| Gender | Budget is not allocated by gender; this is a fairness check, not a retention lever |
| Commute distance, manager rating, work-life balance score | Columns are not in the dataset |
| Exit reason | Only known after a person leaves, so it would leak the answer |

---

## Data Cleaning

**Why:** Wrong data gives wrong decisions. For example, `it`, `IT` and `I.T` would be counted as three departments, and duplicate rows would count one employee twice. I inspected first and changed things only after that.

| Problem found | How many | What I did |
|---|---|---|
| Duplicate rows | 40 | Removed (same employee ID and same values, so true copies) |
| Different spellings of the same value | Department 20 spellings for 5 departments, Attrition 8 spellings of Yes / No, plus Gender, Job level, Overtime and Work mode | Mapped each to one standard label |
| Impossible Age (below 18 or above 65, such as 5 and 200) | 5 | Set to missing, because the true age is unknown |
| Promotion gap larger than tenure | 6 | Set the gap to missing and kept tenure (tenure is a core hypothesis column) |
| Missing text values | Department 22, Gender 29, JobLevel 29, Overtime 44, WorkMode 36 | Labelled `Unknown`, so no category is guessed |
| Missing numeric values | Age 49, TenureYears 58, MonthlySalary 73, JobSatisfaction 88, PerformanceRating 58, YearsSinceLastPromotion 108, TrainingHoursLastYear 110 | Left as missing (NULL in MySQL), not filled |
| Target column (Attrition) | 0 missing | Never filled or changed |
| Data types | Whole-number columns had decimals | Converted to whole numbers so MySQL import works |

**Other checks:**

- Ranges checked: job satisfaction and performance rating (1 to 5), salary (₹20,000 to ₹2,00,000), training hours (0 to 80), tenure (0 to 25). No violations.
- New columns: `AttritionFlag` (1 or 0), `TenureBand` (under 2 / 2 to 5 / over 5 years), `SalaryBand` (low below ₹50,000, mid up to ₹1,00,000, high above), `SatisfactionGroup` (low 1 to 2, medium 3, high 4 to 5) and `PromotionGapBand` (0 to 1, 2 to 3, 4+ years).

**Decision on missing values:** The highest missing share was 7.4%. Removing these rows would throw away good data, and filling them with a mean or median would pull every group towards the average and hide real differences. So numeric gaps were left as they are, and each analysis leaves out only the rows that are missing for that column.

**Result:** 1,500 raw rows became **1,460 clean rows and 19 columns**. Leavers: 339 (23.2%).

---

## Exploratory Data Analysis (EDA)

**Why EDA:** To ask questions of the clean data, test the hypotheses and find where employees are leaving.

### Metrics used

| Metric | Formula | Meaning |
|---|---|---|
| Attrition rate | leavers / employees x 100 | Out of 100 employees in a group, how many left |
| Leavers | sum of AttritionFlag | Number of employees who left |
| n (employees) | count of employees in the group | Size of the group, shown next to every rate |
| Rate vs overall | group rate - overall rate | How far a group is from the company average (in points) |
| Share of leavers | group leavers / all leavers | How much of the total loss comes from one group |

**Rules followed:** Rates are compared, not counts, because a big group always has more leavers. Group size is always shown. Rows marked `Unknown` or missing are left out of the test that uses that column. A hypothesis was marked correct, incorrect or partially correct by comparing the rates, and **a difference under 4 percentage points was treated as no real difference.** This is a rule of thumb, not a statistical test.

### Findings

**1. Department (H1)**

| Department | Employees | Leavers | Attrition rate |
|---|---|---|---|
| Sales | 363 | 98 | 27.0% |
| Finance | 220 | 55 | 25.0% |
| IT | 361 | 80 | 22.2% |
| HR | 159 | 34 | 21.4% |
| Operations | 335 | 65 | 19.4% |

Sales is highest, but Finance is only 2.0 points behind. Operations is lowest (19.4%).

**2. Tenure (H2)**

| Tenure | Employees | Leavers | Attrition rate |
|---|---|---|---|
| Under 2 yrs | 387 | 154 | 39.8% |
| 2 to 5 yrs | 345 | 85 | 24.6% |
| Over 5 yrs | 670 | 89 | 13.3% |

**3. Overtime (H3)**

| Overtime | Employees | Leavers | Attrition rate |
|---|---|---|---|
| Yes | 425 | 150 | 35.3% |
| No | 991 | 172 | 17.4% |

**4. Salary band (H4):** low below ₹50,000, mid ₹50,000 to under ₹1,00,000, high ₹1,00,000 and above (monthly)

| Salary band | Employees | Leavers | Attrition rate |
|---|---|---|---|
| Low | 721 | 177 | 24.5% |
| Mid | 462 | 104 | 22.5% |
| High | 204 | 42 | 20.6% |

**5. Job satisfaction (H5):** low = score 1 to 2, medium = 3, high = 4 to 5

| Satisfaction | Employees | Leavers | Attrition rate |
|---|---|---|---|
| Low | 394 | 113 | 28.7% |
| Medium | 417 | 92 | 22.1% |
| High | 561 | 107 | 19.1% |

**6. Promotion gap (H6)**

| Years since promotion | Employees | Leavers | Attrition rate |
|---|---|---|---|
| 0 to 1 yrs | 842 | 227 | 27.0% |
| 2 to 3 yrs | 349 | 59 | 16.9% |
| 4+ yrs | 161 | 25 | 15.5% |

**7. Highest-risk segments (tenure x overtime)**

| Tenure | Overtime | Employees | Leavers | Attrition rate |
|---|---|---|---|---|
| Under 2 yrs | Yes | 107 | 65 | 60.7% |
| 2 to 5 yrs | Yes | 113 | 43 | 38.1% |
| Under 2 yrs | No | 270 | 82 | 30.4% |
| Over 5 yrs | Yes | 193 | 39 | 20.2% |
| 2 to 5 yrs | No | 224 | 37 | 16.5% |
| Over 5 yrs | No | 455 | 46 | 10.1% |

Overtime roughly doubles the rate inside the same tenure group (for new joiners, 60.7% vs 30.4%).

**8. Where the leavers come from (department)**

| Department | Leavers | Share of leavers | Share of employees |
|---|---|---|---|
| Sales | 98 | 29.5% | 25.2% |
| IT | 80 | 24.1% | 25.1% |
| Operations | 65 | 19.6% | 23.3% |
| Finance | 55 | 16.6% | 15.3% |
| HR | 34 | 10.2% | 11.1% |

Sales has 25.2% of the employees but 29.5% of the leavers. Shares are out of 332 leavers whose department is known.

---

## SQL Analysis

**Why SQL:** The same questions were asked again in MySQL as a **cross-check**. The SQL results match Python. SQL is also the main tool analysts use to query company data.

File: `SQL/hr_attrition_analysis.sql`. The clean CSV is loaded with `LOAD DATA LOCAL INFILE`. `NULLIF` turns empty cells into NULL, because empty numbers can otherwise be stored as 0.

| Query | What it does | What it showed |
|---|---|---|
| Check 0 | Verifies the import: rows, unique IDs, leavers and missing counts | 1,460, 1,460, 339 and the same missing counts as Python |
| Query 1 | Overall employees, leavers and attrition rate | 23.2% is the baseline |
| Query 2 (H1) | Department-wise rate and gap against the overall rate (subquery) | Sales 27.0%, Finance 25.0%, Operations 19.4% |
| Query 3 (H2) | Tenure bands built with `CASE WHEN` | 39.8% for under 2 years, 13.3% for over 5 years |
| Query 4 (H3) | Overtime-wise rate | 35.3% vs 17.4% |
| Query 5 (H4) | Salary bands built with `CASE WHEN` | Low 24.5%, high 20.6%, a small gap |
| Query 6 (H5) | Satisfaction groups built with `CASE WHEN` | Low 28.7%, high 19.1% |
| Query 7 (H6) | Promotion gap bands built with `CASE WHEN` | 4+ years 15.5%, 0 to 1 year 27.0% |
| Query 8 | Departments above the overall rate (subquery in `FROM` and `WHERE`) | Only Sales and Finance |
| Query 9 | Tenure x overtime segments with at least 50 employees | New joiners with overtime: 60.7% |

The bands in Query 3 to 7 are rebuilt in SQL with `CASE WHEN`, so they also act as a check on the Python bands.

---

## Power BI Dashboard

File: `Power BI Dashboard/HR_Attrition_Dashboard.pbix`

The dashboard has one page. Each visual answers one question. Rows with `Unknown` are filtered out of the charts, and all bar and column axes start at 0.

| Visual | Question it answers | Why this chart | Another option | What it shows |
|---|---|---|---|---|
| 3 KPI cards (Employees, Leavers, Attrition Rate) | How big is the problem? | One headline number each, quick to read | Gauge | 1,460 employees, 339 leavers, 23.2% |
| Bar chart: Which Department Has the Highest Attrition? | Where is the risk highest? (H1) | Department names are long, so a horizontal bar reads well | Column chart | Sales 27.0%, Finance 25.0%, Operations 19.4% |
| Column chart: When Do Employees Leave? | At what career stage? (H2) | 3 ordered groups are easy to compare | Line chart (suggests continuous time) | Falls from 39.8% to 13.3% |
| Donut chart: Which Departments Do Leavers Come From? | How many people left from each department? | Leavers add up to 100% of the total | Bar chart of leaver counts | Sales 29.5% of leavers, IT 24.1% |
| Column chart: Do Less Satisfied Employees Leave More? | Is satisfaction an early warning? (H5) | Shows the fall from low to high | Table | 28.7% for low, 19.1% for high |
| Column chart: Does Overtime Increase Attrition? | Does workload push people out? (H3) | Two bars show the gap clearly | Two cards | 35.3% vs 17.4% |
| Table: Who Is Most at Risk? (Tenure x Overtime) | Where should the budget go first? | Colour scale shows risk, sorted by rate | Matrix heatmap | New joiners with overtime: 60.7% |
| Slicers (Job Level, Work Mode) | Does the pattern change for a group? | Columns not used in the hypotheses, so they add a new view | Department slicer | Filter every visual |

### Why only one donut chart

Pie and donut charts work only for the share of one total with few slices. I used one donut for the share of leavers by department (it adds up to 100% of leavers, with 5 slices). Attrition rates do not add up to 100%, so they use bar and column charts.

### Power BI measures

Created in this order (a measure must exist before another one uses it): Total Employees, Leavers, Attrition Rate, Overall Attrition Rate, Rate vs Overall (pts). The overall rate ignores slicers, so every segment is compared with the company-wide 23.2%.

---

## Analysis Type

- **Descriptive:** what happened (attrition rates by segment).
- **Diagnostic:** why it happened (hypothesis tests, and the tenure check for H6).
- **Prescriptive:** what to do (the recommendations below).
- **Not predictive:** no model was built to predict who will leave.

---

## Key Insights

1. **Overall attrition is 23.2%.** 339 of 1,460 employees left.
2. **Tenure matters most.** Under 2 years 39.8%, 2 to 5 years 24.6%, over 5 years 13.3%.
3. **Overtime doubles the rate.** 35.3% vs 17.4%, and the gap stays inside every tenure group.
4. **The riskiest group is new joiners with overtime:** 60.7% (65 of 107), which is about 19% of all leavers from one small group.
5. **Low job satisfaction leaves more** (28.7% vs 19.1%), so the survey can work as an early warning.
6. **Sales has the highest attrition and the most leavers** (98, 29.5% of leavers with a known department), but Finance is close, so department alone is a weak guide.
7. **Salary band and promotion gap did not explain attrition.** The promotion result is a tenure effect.

---

## Recommendations

1. **Start with new joiners (under 2 years).** Add onboarding support, early check-ins and mentoring.
2. **Control overtime for new joiners first,** then for the 2 to 5 year group (38.1% with overtime).
3. **Use the satisfaction survey as an early warning.** Hold stay-interviews with employees who score low.
4. **Look at Sales first among departments,** but combine it with tenure and overtime, because Finance is close.
5. **Do not start a company-wide salary correction based on this data.** Salary band showed only a small gap.
6. **Do not treat a long promotion gap as the driver here.** Tenure explains that pattern.

---

## Limitations

- **The data is simulated.** Patterns were built into it, so results show the method and not real HR facts.
- **It is a snapshot.** There is no trend over time, and the results show links, not proof of cause.
- **No statistical significance tests were run.** Verdicts use a rule of thumb (a gap under 4 points is no real difference). Small gaps may be chance.
- **Missing numeric values were not filled,** so each analysis uses a slightly different number of rows (for example 1,402 for tenure and 1,372 for satisfaction).
- **Factors were generated mostly independently,** which is simpler than real HR data, where factors affect each other.
- **No cost data.** The data has no salary cost of hiring or training, so the money impact of attrition is not calculated.
- **The Power BI file reads data from a local file path.** To refresh it on another computer, update the path in Transform data > Data source settings.

---

## Challenges and How I Solved Them

| Challenge | How I solved it |
|---|---|
| Impossible values (age 5 and 200, promotion gap larger than tenure) | Found them with range and logic checks and set them to missing instead of guessing |
| Empty numeric cells could load as 0 in MySQL | Used `NULLIF` in `LOAD DATA` and verified with a check query |
| H6 came out opposite to the expectation | Compared promotion gap inside each tenure band and found that tenure was the real reason |
| `Unknown` values had to be handled the same way everywhere | Filtered them in Python, SQL and Power BI |
| Power BI table total showed 22.9% while the card showed 23.2% | Rows with unknown tenure or overtime were excluded from the table, so I turned the total row off |
| A summary table did not show in Colab | Only the last line of a cell is displayed, so I moved it to the end of the cell |
| Notebook output looked different after running a cell twice | Used Restart and run all so that outputs match the text |
| Python, SQL and Power BI should agree | Cross-checked totals, group rates and the tenure x overtime table in all three, and tested a slicer filter |

---

## Learnings

- A good business problem comes first. Tools come after.
- A rate with its group size is more honest than a count.
- A result can look wrong because of a third factor (tenure), so check before accepting it.
- A hypothesis that fails is still a useful result.
- Inspect data before changing it, and explain every cleaning decision.
- Choose a chart because of the question it answers, not for variety.
- Cross-checking the same numbers in three tools builds trust in the analysis.
- Always state limitations. Simulated data and the lack of significance tests affect how far the results can be trusted.

---

## Repository Structure and How to Run

```
HR_Employee_Attrition_Analysis/
|-- Data/
|   |-- hr_attrition_raw.csv
|   |-- hr_attrition_clean.csv
|-- Notebook/
|   |-- HR_Employee_Attrition_Analysis_Cleaning_EDA_and_Hypotheses_Testing.ipynb
|-- SQL/
|   |-- hr_attrition_analysis.sql
|-- Power BI Dashboard/
|   |-- HR_Attrition_Dashboard.pbix
|   |-- Dashboard_screenshot.png
|-- README.md
```

**Python:** Open the notebook in Google Colab, upload `hr_attrition_raw.csv`, and run all cells. Part 1 creates `hr_attrition_clean.csv`, and Part 2 reads it.

**SQL:** Open `hr_attrition_analysis.sql` in MySQL Workbench. To import the CSV, enable `local_infile` on the MySQL server (`SET GLOBAL local_infile = 1;`) and add `OPT_LOCAL_INFILE=1` in the connection (Advanced tab). Change the file path in the `LOAD DATA` step, run it, then check the output of Check 0 before running the queries.

**Power BI:** Open the `.pbix` file in Power BI Desktop. If the data does not refresh, update the file path in Data source settings.

---

## Future Improvements

- Run statistical significance tests (such as chi-square) to check that the differences between groups are not due to chance.
- Analyse **high performers** separately to see if top talent leaves more.
- Estimate the **cost of attrition** with a replacement cost assumption (for example, using the range reported by Gallup).
- Add correlation checks and a **predictive model** for early warning.
- Repeat the same workflow on real or time-based HR data.

---

## Author

**Shubham Bhatt** | Aspiring Data Analyst <br>
GitHub: [Shubh009-DataAnalyst](https://github.com/Shubh009-DataAnalyst)
