-- Project: Global Layoffs Data Cleaning & Analysis
-- Author: Raghuraam S P
-- Part 3: Exploratory Data Analysis

USE global_layoffs;

-- Q1. Overall layoff statistics

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT company) AS total_companies,
    COUNT(DISTINCT country) AS total_countries,
    SUM(total_laid_off) AS total_employees_laid_off,
    MAX(total_laid_off) AS largest_single_layoff,
    ROUND(AVG(percentage_laid_off) * 100, 2)
        AS average_layoff_percentage
FROM layoffs_staging;


-- Q2. Top 10 companies by layoffs

SELECT
    company,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging
WHERE total_laid_off IS NOT NULL
GROUP BY company
ORDER BY total_layoffs DESC
LIMIT 10;


-- Q3. Top 10 most affected industries

SELECT
    industry,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging
WHERE total_laid_off IS NOT NULL
GROUP BY industry
ORDER BY total_layoffs DESC
LIMIT 10;


-- Q4. Top 10 most affected countries

SELECT
    country,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging
WHERE total_laid_off IS NOT NULL
GROUP BY country
ORDER BY total_layoffs DESC
LIMIT 10;


-- Q5. Year-wise layoff trends
-- 2020 and 2023 contain partial-year data.

SELECT
    YEAR(`date`) AS layoff_year,
    SUM(total_laid_off) AS total_layoffs
FROM layoffs_staging
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`)
ORDER BY layoff_year;


-- Q6. Monthly layoffs and cumulative totals

WITH monthly_layoffs AS (
    SELECT
        DATE_FORMAT(`date`, '%Y-%m') AS layoff_month,
        SUM(total_laid_off) AS total_layoffs
    FROM layoffs_staging
    WHERE `date` IS NOT NULL
    GROUP BY DATE_FORMAT(`date`, '%Y-%m')
)
SELECT
    layoff_month,
    total_layoffs,
    SUM(total_layoffs) OVER (
        ORDER BY layoff_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS rolling_total
FROM monthly_layoffs
ORDER BY layoff_month;


-- Q7. Top 10 reported 100% workforce reductions
-- A 100% layoff does not necessarily indicate closure.

SELECT
    company,
    industry,
    country,
    total_laid_off,
    `date`
FROM layoffs_staging
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC
LIMIT 10;


-- Q8. Top 5 company ranks by layoffs each year
-- DENSE_RANK includes companies with tied rankings.

WITH yearly_layoffs AS (
    SELECT
        company,
        YEAR(`date`) AS layoff_year,
        SUM(total_laid_off) AS total_layoffs
    FROM layoffs_staging
    WHERE `date` IS NOT NULL
        AND total_laid_off IS NOT NULL
    GROUP BY company, YEAR(`date`)
),
ranked_layoffs AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY layoff_year
            ORDER BY total_layoffs DESC
        ) AS company_rank
    FROM yearly_layoffs
)
SELECT *
FROM ranked_layoffs
WHERE company_rank <= 5
ORDER BY layoff_year, company_rank;


-- Key Findings:
-- Total reported layoffs: 383659
-- Unique companies: 1628
-- Countries covered: 51
-- Highest company layoffs: Amazon (18150)
-- Most affected industry: Consumer (45182)
-- Most affected country: United States (256559)
-- Highest annual total: 2022 (160661)
-- Highest monthly total: January 2023 (84714)
-- Largest reported 100% reduction: Katerra (2434)

-- Data Limitations:
-- Missing numerical values are preserved as NULL.
-- Average layoff percentage is unweighted.
-- Time-based analysis excludes 500 layoffs with missing dates.
-- Results represent reported layoffs within the dataset,
-- not all layoffs worldwide.