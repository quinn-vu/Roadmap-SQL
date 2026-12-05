-- Exploratoty Data Analysis: EDA
-- Herer we are just going to explore the data and find trends or patterns or anything interesting like outlier
-- Normally whne you start the EDA process you have some idea of what you're looking for
-- with this infor we re just going to look around and see what we find


SELECT *
FROM layoffs_staging2;


-- EASIER QUERIES

SELECT MAX(total_laid_off)
FROM layoffs_staging2;


-- Loooking at Percentage to see how big these layoff were
SELECT  MAX(percentage_laid_off), MIN(percentage_laid_off)
FROM layoffs_staging2
WHERE percentage_laid_off IS NOT NULL;

-- Which companies had 1 which is basically 100 percent of they company laid off
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off =1;
-- these are mostly startups it looks like who all went out of businuess during this time

-- if we order by Funds_raised_millions we can see how big some of these companies were
SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off =1
ORDER BY funds_raised_millions DESC;
-- BritishVolt looks like an Ev company, Quibi- I recognized that company - raided like 2 billions dollars and went under- ouch

-- SOMEWHAT TOUGHER AND MOSTLY USING GROUP BY ------

-- Companies with the biggest single layoffs
SELECT company, total_laid_off
FROM layoffs_staging2
ORDER BY 2 DESC
LIMIT 5;
-- now that just on a sigle day

-- Companies with the most total layoffs
SELECT company, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC
LIMIT 5;


-- by location
SELECT location,SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY location
ORDER BY 2 DESC;

-- this is total in the past 3 years or in the dataset
SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

SELECT YEAR(date), SUM(total_laid_off)
FROM layoffs_staging2
WHERE YEAR(date) IS NOT NULL
GROUP BY YEAR(date)
ORDER BY 1 ASC;


SELECT month(date), SUM(total_laid_off)
FROM layoffs_staging2
WHERE month(date) IS NOT NULL
GROUP BY month(date)
ORDER BY 1 ASC;

SELECT substring(date,1,7), SUM(total_laid_off)
FROM layoffs_staging2
WHERE month(date) IS NOT NULL
GROUP BY substring(date,1,7)
ORDER BY 1 ASC;



SELECT industry, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 ASC;

SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 ASC;


-- TOUGHER QUERIES----------------------------------

-- Ealier we looked at Companies with the most layoffs. Now let's look at that per year. It's a little more diffcult.

WITH Company_year AS
(
SELECT company, YEAR(date) AS years, SUM(total_laid_off) as total_laid_off
FROM layoffs_staging2
WHERE YEAR(date) IS NOT NULL
GROUP BY company, YEAR(date)
),
Company_Year_RANK AS 
(
SELECT company, years, total_laid_off, DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Company_year
)
SELECT company, years, total_laid_off, ranking
FROM Company_Year_RANK
WHERE ranking <= 3
AND years is not null
ORDER BY years ASC, total_laid_off DESC;

-- Rolling total of Layoffs Per Month
SELECT substring(date,1,7) AS Month, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE month(date) IS NOT NULL
GROUP BY Month
ORDER BY 1 ASC; 

-- now we use it in CTE so we can wuery off of it

WITH DATE_CTE AS
(
SELECT substring(date,1,7) AS Month, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE month(date) IS NOT NULL
GROUP BY Month
ORDER BY 1 ASC
)
SELECT Month, SUM(total_laid_off) over (ORDER BY Month ASC) AS Rolling_total
FROM DATE_CTE
ORDER BY Month ASC;
