-- Data CLeaning

SELECT *
FROM layoffs;

-- Remove duplicates
-- Standardize data
-- Null or blank values
-- remove any columns

-- It is not good to use raw data so we create a duplicate(staging) and perform all operations on it
CREATE TABLE layoffs_staging
LIKE layoffs;

-- Inserting data from layoffs to layoffs_staging
INSERT layoffs_staging
SELECT *
FROM layoffs;

SELECT COUNT(*) FROM layoffs_staging; -- Returns 564 no. of rows

-- now we need to remove dulicates but we dont have any row_no or id...so we create one
SELECT *,
row_number() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging; -- if any row gives row_num as 2 or above it means it is a duplicate

WITH duplicate_CTEs AS
(SELECT *,
row_number() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_CTEs
WHERE row_num>1; -- this query retuns empty means no row_num=2 so no duplicates

-- Incase we get any duplicate we need to remove them but not all...keep 1 instance of that
-- now to remove duplicates lets put them in staging 2 database so that we can filter on row_nums and delete whose values are =2


CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM layoffs_staging2; -- table with empty rows created

-- now we insert values 

INSERT INTO layoffs_staging2
SELECT *,
row_number() OVER(PARTITION BY company,location,industry,total_laid_off,percentage_laid_off,`date`,stage,country,funds_raised_millions) AS row_num
FROM layoffs_staging;

SELECT *
FROM layoffs_staging2; -- now we can see the values in staging 2 

-- now we can delete them 

SET SQL_SAFE_UPDATES = 0;

DELETE 
FROM layoffs_staging2
WHERE row_num>1;

SELECT * -- just for checking if deleted or not
FROM layoffs_staging2;

-- Now removing duplicates is done.


-- Standardizing data: finding issues ind ata and fix them


-- trimming the company name
SELECT company,TRIM(company)
FROM layoffs_staging2;
-- updating company to trimmed company name 
UPDATE layoffs_staging2
SET company=TRIM(company);

SELECT distinct industry
FROM layoffs_staging2
ORDER BY 1;

-- now suppose we have industry as crypto and crypto currency diff we can merge them into one (we only have crypto in our table this is just for understanding purpose)
SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Cryto%';

UPDATE layoffs_staging2
SET industry='Crypto'
WHERE industry LIKE 'Cryto%';

-- lets take a look at location
SELECT distinct location
FROM layoffs_staging2
ORDER BY 1;
-- every value is unique no issue

-- now country
SELECT distinct country
FROM layoffs_staging2
ORDER BY 1; 
-- we found 2 values (united states)  and (united states.)  so fix it
SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1; -- this query removes the . from united states. and changes it to united states

-- now update this in our staging2 table
UPDATE layoffs_staging2
SET country=TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

-- just to check if . is removed or not
SELECT * 
FROM layoffs_staging2;-- . is removed

-- Date column is in text format we need to change it date format
SELECT `date`,
STR_TO_DATE(`date`,'%m/%d/%Y') -- always keep m and d small and Y capital it is standard date format in SQL
FROM layoffs_staging2;

-- now lets update this date column into our original table
UPDATE layoffs_staging2
SET `date`= STR_TO_DATE(`date`,'%m/%d/%Y');

-- for checking if date changed correctly or not
SELECT `date`
FROM layoffs_staging2;

-- now it is changed into date format but still it is in text data type not date
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE; 
-- this changes text into date format

-- For handling empty or null values

-- Suppose we have two rows of Airbnb company in one row industry = travel and other is empty so we can fill the epmty one as travel.
SELECT *
FROM layoffs_staging2
WHERE company='Airbnb';

-- for changing the empty rows into travel we first need to convert them into null and then values.
UPDATE layoffs_staging2
SET industry=NULL
WHERE industry='';-- now empty rows or Airbnb is converted to null

-- i am not executing the below queries bcoz i only had one row of airbnb and that was empty so join will not work.

-- SELECT t1.industry, t2.industry
-- FROM layoffs_staging2 t1
-- JOIN layoffs_staging2 t2
-- 	ON t1.company=t2.comapny
-- WHERE (t1.industry IS NULL OR t1.industry='')
-- AND t2.industry IS NOT NULL;

-- UPDATE layoffs_staging2
-- JOIN layoffs_staging2 t2
-- 	ON t1.company=t2.comapny
-- SET t1.industry=t2.industry
-- WHERE t2.industry IS NOT NULL;

-- for my case i need to fill that empty with travel (i have already converted it to null before)
UPDATE layoffs_staging2
SET industry = 'Travel'
WHERE company = 'Airbnb' AND industry IS NULL;

-- lets check for bally
SELECT * 
FROM  layoffs_staging2
WHERE company LIKE 'Bally%';
-- there is only one row of bally and indstry of bally is null 

-- now we want to delete those rows whose
DELETE
FROM  layoffs_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

-- for dropping a column in table
-- we created this row_num and dont need anymore

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

-- lets see if row_num column is deleted or not
SELECT *
FROM  layoffs_staging2









