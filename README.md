# Global Layoffs Data Cleaning & Analysis Using SQL

## Project Overview

This project explores global layoff trends between March 2020 and March 2023 using MySQL. It focuses on transforming raw data into a cleaned dataset and performing exploratory data analysis to identify patterns across companies, industries, countries and time periods.

## Tools & Technologies

- MySQL
- MySQL Workbench
- Git & GitHub

## Dataset

- Original records: 2,361
- Cleaned records: 1,995
- Original columns: 9
- Unique companies in cleaned data: 1,628
- Countries covered: 51
- Date range: March 2020 – March 2023

[Dataset Source – Alex The Analyst](https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/layoffs.csv)

## Data Cleaning Process

- Created a staging table to preserve the original dataset.
- Identified and removed 5 duplicate records.
- Removed unnecessary whitespace.
- Standardized industry and country names.
- Converted date and percentage columns into appropriate data types.
- Recovered missing industry values using SELF JOIN.
- Replaced remaining missing industry and stage values with Unknown.
- Removed 361 records missing both layoff metrics from the staging table.
- Preserved missing numerical values as NULL.
- Validated the cleaned dataset for duplicates and invalid numerical values.

## Data Cleaning Results

| Metric | Count |
|---|---:|
| Original records | 2,361 |
| Duplicates removed | 5 |
| Records excluded due to missing layoff metrics | 361 |
| Final cleaned records | 1,995 |
| Remaining duplicates | 0 |
| Invalid numerical records | 0 |

## Business Questions

1. What is the overall scale of reported layoffs?
2. Which 10 companies recorded the highest layoffs?
3. Which industries were most affected?
4. Which countries recorded the highest layoffs?
5. How did layoffs change over the years?
6. How did monthly layoffs accumulate over time?
7. Which companies reported 100% workforce reductions?
8. Which companies ranked highest in layoffs each year?

## Key Findings

| Metric | Result |
|---|---|
| Total reported layoffs | 383,659 |
| Most affected company | Amazon – 18,150 |
| Most affected industry | Consumer – 45,182 |
| Most affected country | United States – 256,559 |
| Highest annual total | 2022 – 160,661 |
| Highest monthly total | January 2023 – 84,714 |
| Largest reported 100% workforce reduction | Katerra – 2,434 |
| Average reported layoff percentage | 25.80% |

## SQL Concepts Demonstrated

- Data Definition Language (DDL)
- Data Manipulation Language (DML)
- Aggregate Functions
- GROUP BY and ORDER BY
- SELF JOIN
- Subqueries
- Common Table Expressions (CTEs)
- ROW_NUMBER()
- DENSE_RANK()
- Window Functions
- Date and String Functions
- Data Quality Validation

## Project Structure

    Global-Layoffs-SQL-Analysis/
    ├── layoffs.csv
    ├── 01_database_setup.sql
    ├── 02_data_cleaning.sql
    ├── 03_data_analysis.sql
    ├── README.md
    └── screenshots/

## How to Run

1. Download or clone this repository.
2. Open MySQL Workbench.
3. Execute the database creation and raw table creation statements in 01_database_setup.sql.
4. Import layoffs.csv into the raw layoffs table using the Table Data Import Wizard.
5. Execute the remaining setup statements to create the staging table.
6. Run 02_data_cleaning.sql once on the fresh staging table.
7. Run 03_data_analysis.sql to explore the business insights.

MySQL 8.0 or later is required for CTEs and window functions.

## Data Limitations

- The dataset represents reported layoffs rather than all layoffs worldwide.
- Missing numerical values are not treated as zero.
- The average layoff percentage is an unweighted average.
- The years 2020 and 2023 contain partial-year data.
- Time-based analysis excludes 500 reported layoffs associated with missing dates.
- A reported 100% workforce reduction does not necessarily indicate permanent company closure.
- Records missing both layoff metrics are retained in the original raw table but excluded from the cleaned dataset.

## Acknowledgements

The dataset was sourced from Alex The Analyst's public GitHub repository. AI-assisted guidance was used during SQL development and documentation. Queries were executed and results were verified in MySQL Workbench.

## Author

**Raghuraam S P**

- [LinkedIn](https://www.linkedin.com/in/raghuraam-s-p-1b0961348)
- [GitHub](https://github.com/Raghuraam21)
- [Portfolio](https://raghuraam-portfolio.vercel.app/)
