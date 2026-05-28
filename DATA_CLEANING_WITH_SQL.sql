CREATE TABLE company_layoffs (
    company VARCHAR(100),
    location VARCHAR(100),
    industry VARCHAR(100),
    total_laid_off INT,
    percentage_laid_off NUMERIC(5, 4),
    date DATE,
    stage VARCHAR(50),
    country VARCHAR(100),
    funds_raised_millions INT
);

-- Remove duplicates
-- Standardize the data
-- Null values or blank values
-- Remove any columns

--See duplicate rows
WITH duplicate_cte AS (
SELECT *,
ROW_NUMBER() OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 
date, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1

--verify the duplicates
SELECT * FROM layoffs_staging
WHERE company = 'Cazoo'

--Drop duplicates rows
--creating another table for storing the new column "row_num"
CREATE TABLE layoffs_staging2
AS (SELECT *,
ROW_NUMBER() OVER(PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, 
date, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging)

--Delete the duplicates
DELETE 
FROM layoffs_staging2
WHERE row_num > 1

--Removing the white spaces
UPDATE layoffs_staging2
SET company = TRIM(company),
	industry = TRIM(industry),
	stage = TRIM(stage),
	country = TRIM(country)
--Standardize the industry column
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%'

UPDATE layoffs_staging2
SET country = 'United States'
WHERE country LIKE 'United States.'

--Drop the column
ALTER TABLE layoffs_staging2
DROP COLUMN row_num