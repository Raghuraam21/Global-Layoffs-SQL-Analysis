-- Project: Global Layoffs Data Cleaning & Analysis
-- Author: Raghuraam S P
-- Part 2: Data Cleaning

USE global_layoffs;

-- 1. Inspect staging data
SELECT * FROM layoffs_staging;

-- 2. Identify duplicate records
WITH duplicate_cte AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY company, location, industry,
            total_laid_off, percentage_laid_off,
            `date`, stage, country, funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- 3. Add a unique row identifier
ALTER TABLE layoffs_staging
ADD COLUMN row_id INT AUTO_INCREMENT PRIMARY KEY;

-- Disable safe updates for cleaning operations
SET SQL_SAFE_UPDATES = 0;

-- 4. Remove duplicate records
DELETE FROM layoffs_staging
WHERE row_id IN (
    SELECT row_id
    FROM (
        SELECT row_id,
            ROW_NUMBER() OVER (
                PARTITION BY company, location, industry,
                total_laid_off, percentage_laid_off,
                `date`, stage, country, funds_raised_millions
                ORDER BY row_id
            ) AS row_num
        FROM layoffs_staging
    ) AS duplicates
    WHERE row_num > 1
);

-- Verify record count after duplicate removal
SELECT COUNT(*) AS records_after_duplicates
FROM layoffs_staging;

-- 5. Remove unwanted whitespace
UPDATE layoffs_staging
SET company = TRIM(company)
WHERE LENGTH(company) <> LENGTH(TRIM(company));

-- 6. Standardize industry names
UPDATE layoffs_staging
SET industry = 'Crypto'
WHERE industry IN ('Crypto Currency', 'CryptoCurrency');

-- 7. Standardize country names
UPDATE layoffs_staging
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE '%.';

-- 8. Convert date format
UPDATE layoffs_staging
SET `date` = STR_TO_DATE(
    NULLIF(TRIM(`date`), ''), '%m/%d/%Y'
);

ALTER TABLE layoffs_staging
MODIFY COLUMN `date` DATE;

-- 9. Recover missing industry values using SELF JOIN
UPDATE layoffs_staging AS t1
JOIN layoffs_staging AS t2
    ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry IS NULL OR TRIM(t1.industry) = '')
    AND t2.industry IS NOT NULL
    AND TRIM(t2.industry) <> '';

-- 10. Handle remaining missing categorical values
UPDATE layoffs_staging
SET industry = 'Unknown'
WHERE industry IS NULL OR TRIM(industry) = '';

UPDATE layoffs_staging
SET stage = 'Unknown'
WHERE stage IS NULL OR TRIM(stage) = '';

-- 11. Remove records missing both layoff metrics
-- Original records remain available in the raw table.

DELETE FROM layoffs_staging
WHERE total_laid_off IS NULL
    AND (
        percentage_laid_off IS NULL
        OR TRIM(percentage_laid_off) = ''
    );

-- 12. Convert percentage column to numerical format
UPDATE layoffs_staging
SET percentage_laid_off = NULL
WHERE TRIM(percentage_laid_off) = '';

ALTER TABLE layoffs_staging
MODIFY COLUMN percentage_laid_off DECIMAL(5,4);

-- Restore safe updates
SET SQL_SAFE_UPDATES = 1;

-- 13. Final data quality validation

-- Compare original and cleaned record counts
SELECT
    (SELECT COUNT(*) FROM layoffs) AS original_records,
    (SELECT COUNT(*) FROM layoffs_staging) AS cleaned_records;

-- Verify that no duplicates remain
WITH duplicate_cte AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY company, location, industry,
            total_laid_off, percentage_laid_off,
            `date`, stage, country, funds_raised_millions
            ORDER BY row_id
        ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- Check for invalid numerical values
SELECT *
FROM layoffs_staging
WHERE total_laid_off < 0
    OR percentage_laid_off < 0
    OR percentage_laid_off > 1
    OR funds_raised_millions < 0;

-- Verify date range
SELECT
    MIN(`date`) AS earliest_date,
    MAX(`date`) AS latest_date
FROM layoffs_staging;

-- Verify percentage range
SELECT
    MIN(percentage_laid_off) AS minimum_percentage,
    MAX(percentage_laid_off) AS maximum_percentage
FROM layoffs_staging;

-- Final cleaned dataset
SELECT * FROM layoffs_staging;

-- Cleaning Summary:
-- Original records: 2361
-- Duplicate records removed: 5
-- Records missing both layoff metrics removed: 361
-- Final cleaned records: 1995
-- Remaining duplicates: 0
-- Invalid numerical records: 0