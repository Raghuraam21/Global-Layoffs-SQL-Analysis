-- Project: Global Layoffs Data Cleaning & Analysis
-- Author: Raghuraam S P
-- Tool: MySQL
-- Dataset: Global Layoffs (2020-2023)

-- 1. Create database
CREATE DATABASE IF NOT EXISTS global_layoffs;

USE global_layoffs;

-- 2. Create raw data table
CREATE TABLE layoffs (
    company VARCHAR(255),
    location VARCHAR(255),
    industry VARCHAR(255),
    total_laid_off INT,
    percentage_laid_off VARCHAR(50),
    `date` VARCHAR(50),
    stage VARCHAR(100),
    country VARCHAR(100),
    funds_raised_millions INT
);

-- 3. Import layoffs.csv using MySQL Workbench
-- Table Data Import Wizard into the layoffs table.

-- 4. Verify imported data
SELECT * FROM layoffs LIMIT 10;

SELECT COUNT(*) AS original_records
FROM layoffs;

-- 5. Create staging table
CREATE TABLE layoffs_staging LIKE layoffs;

-- 6. Copy raw data into staging table
INSERT INTO layoffs_staging
SELECT * FROM layoffs;

-- 7. Verify staging table
SELECT COUNT(*) AS staging_records
FROM layoffs_staging;