-- EXPLORATORY DATA ANALYSIS 
SELECT MAX(total_laid_off),MAX(percentage_laid_off)
FROM layoffs_staging2;

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off=1
ORDER BY funds_raised_millions desc;

SELECT company,sum(total_laid_off) as tot
from layoffs_staging2
group by company
order by 2 desc;

SELECT max(`date`),min(`date`)
from layoffs_staging2;

SELECT year(`date`),sum(total_laid_off) as tot
from layoffs_staging2
group by year(`date`)
order by 1 desc;

-- PROGRESSION OF LAYOFFS USING ROLLING TOTAL
SELECT substring(`date`,1,7) AS `MONTH`,SUM(total_laid_off) as tot
FROM layoffs_staging2
WHERE substring(`date`,1,7) IS NOT NULL
group by `MONTH`
ORDER BY 1 ASC;

WITH ROLLINGTOT AS (
SELECT substring(`date`,1,7) AS `MONTH`,SUM(total_laid_off) as tot
FROM layoffs_staging2
WHERE substring(`date`,1,7) IS NOT NULL
group by `MONTH`
ORDER BY 1 ASC)
SELECT *,SUM(tot) OVER(ORDER by `MONTH`) AS ROLLINGTOTAL
FROM ROLLINGTOT;

SELECT company,year(`date`),sum(total_laid_off)
from layoffs_staging2
group by company,year(`date`)
order by 3 desc;

-- RANKING ACCORDING TO THE NUMBER OF EMPLOYEES LAID OFF

WITH company_year(company,years,total_laid_off) as (
SELECT company,year(`date`),sum(total_laid_off)
from layoffs_staging2
group by company,year(`date`)
),company_year_rank as (
SELECT * ,DENSE_RANK() OVER (PARTITION BY years order by total_laid_off desc) as ranking
from company_year 
where years is not null )
SELECT * FROM company_year_rank
where ranking <=5
order by ranking asc;
