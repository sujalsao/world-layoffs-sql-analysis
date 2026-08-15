-- exploratory data analysis: examinig cleaning and visualizing ata to undestand its structure etc 

SELECT *
FROM layoffs_staging2;

-- lets see which country had most total laid off
SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC; -- US had most laid off 94985

-- lets see which year had most total laid off
SELECT YEAR(`date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 2 DESC;  -- 2023 had 125677 and 2022 had 8633

-- same thing but month and year wise
SELECT substring(`date`,1,7) AS `MONTH`,SUM(total_laid_off)
FROM layoffs_staging2
WHERE substring(`date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1;

-- now lets do rolling sum of this using CTEs
WITH Rolling_total AS
(
SELECT substring(`date`,1,7) AS `MONTH`,SUM(total_laid_off) AS total_off
FROM layoffs_staging2
WHERE substring(`date`,1,7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC
)
SELECT `month`, total_off,SUM(total_off) OVER(ORDER BY `month`) AS Rolling_total
FROM Rolling_total; -- total off will show month wise and rolling total will keep on adding month wise
-- By doing this we cna analyze how many people were laid off or lost job every month

-- now ranking most peoplw laid off  company wise and year wise
SELECT company,YEAR(`date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company,YEAR(`date`)
ORDER BY 3 DESC;


WITH Company_Year (company,years,total_laid_off) AS 
(
SELECT company,YEAR(`date`),SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company,YEAR(`date`)
), Company_Year_Rank AS
(
SELECT *, DENSE_RANK() OVER(PARTITION BY years ORDER BY total_laid_off DESC) AS ranking 
FROM Company_Year
WHERE years IS NOT NULL
)
SELECT *
FROM Company_Year_Rank
WHERE Ranking<=5;





