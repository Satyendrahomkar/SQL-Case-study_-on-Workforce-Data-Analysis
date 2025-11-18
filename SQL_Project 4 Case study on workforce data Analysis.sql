/*PROJECT-
Case_study_on_Workforce_Data_Analysis
           BY
    Satyendra Homkar
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++*/

CREATE DATABASE Case_study_on_Workforce_Data_Analysis
USE Case_study_on_Workforce_Data_Analysis
SELECT * FROM Salary
--------------------------------------------------------------------------------
/* TASK-1-
Investigating the job market based on company size in 2021:
You need to count how many employees are working in different companies,
categorized by size (S, M, L).*/

SELECT company_size,
Count(*) As 'Total Emp'
FROM Salary
WHERE work_year=2021
GROUP BY company_size
--------------------------------------------------------------------------------
/*TASK2-
Top 3 job titles with the highest average salary for part-time positions in 2023:*/

SELECT TOP(3)job_title,
AVG(Salary) As 'AVG Salary'
FROM Salary
WHERE work_year=2023
GROUP BY job_title
ORDER BY [AVG Salary]DESC
--------------------------------------------------------------------------------
/*TASK -3
Countries where mid-level salary is higher than the overall mid-level salary 
in 2023:
Task: Identify countries where the average salary for mid-level employees (MI) is 
greater than the overall average for that level.*/

SELECT company_location,
AVG(Salary) As 'Avg Salary'
FROM Salary
WHERE work_year=2023 AND experience_level='MI' 
AND Salary>(SELECT AVG(salary) FROM Salary WHERE experience_level='MI')
GROUP BY company_location
--------------------------------------------------------------------------------
/*TASK-4
Highest and lowest average salary locations for senior-level employees in 2023:
Task: Identify which countries pay seniorlevel (SE) employees the highest and
lowest average salaries.*/

SELECT company_location,
MAx(salary)as 'high salary',
MIN(Salary)as 'Low Salary'
FROM Salary
WHERE experience_level='SE' AND work_year=2023
GROUP BY company_location
--------------------------------------------------------------------------------
/*TASK-5
Salary growth rates by job title:
Task: Calculate the percentage increase in salaries for various job titles 
between two years (e.g., 2023 and 2024).*/

SELECT
t2023.job_title,
t2023.salary as '2023 salary',
t2024.salary as '2024 salary',
t2024.salary-t2023.salary As 'Difference in salary',
ROUND(((t2024.salary-t2023.salary)/t2023.salary)*100,2) AS 'Percentage'
FROM Salary t2023
JOIN salary t2024 ON t2023.job_title=t2024.job_title
	AND t2023.work_year=2023
	AND t2024.work_year=2024
--------------------------------------------------------------------------------
/* TASK-6
Top three countries with the highest salary growth for entrylevel roles from
2020 to 2023:
Task: Find the countries with the most significant salary growth in 
entry-level positions.*/

SELECT  
t2023.company_location,
ROUND(AVG(t2023.salary),2) as'2023 Salary',
ROUND(AVG(t2024.Salary),2) as '2024 Salary',
ROUND(AVG((t2024.salary-t2023.salary)/t2023.salary)*100,2) AS'Growth Avg',
RANK () OVER(ORDER BY AVG((t2024.salary-t2023.salary)/t2023.salary)*100 DESC) As'RANK'
FROM Salary t2023
JOIN Salary t2024 ON t2023.company_location=t2024.company_location
AND t2023.work_year=2023
AND t2024.work_year=2024
WHERE t2023.experience_level='EN'
GROUP BY t2023.company_location
HAVING COUNT(t2023.experience_level)>50
--------------------------------------------------------------------------------
/*TASK-7
Updating remote work ratio for employees earning more than $90,000 in the US and AU:
Task: Update the remote_ratio foremployees based on their salary and location. */

UPDATE Salary
SET remote_ratio = 100
WHERE salary_in_usd > 90000
  AND employee_residence IN ('US', 'AU');

SELECT *
FROM Salary
WHERE salary_in_usd > 90000
  AND employee_residence IN ('US', 'AU');
--------------------------------------------------------------------------------
/*TASK-8
Salary updates based on percentage increases by level in 2024:
Task: Update the salaries for various experience levels (SE, MI,etc.) 
according to predefined percentage increases.*/

UPDATE Salary
SET salary = salary*
    CASE experience_level
        WHEN 'SE' THEN 1.22   -- 22% increase
        WHEN 'MI' THEN 1.30   -- 30% increase
        WHEN 'EN' THEN 1.20   -- example: 10% increase
        WHEN 'EX' THEN 1.25   -- example: 25% increase
        ELSE 1.00             -- no change for other levels
    END;
--------------------------------------------------------------------------------
/*TAK-9
Year with the highest average salary for each job title:
Task: Identify which year had the highest average salary for each job title.*/

SELECT job_title, work_year, Avg_salary
FROM ( SELECT job_title, work_year,ROUND( AVG(salary),2) As Avg_salary,
ROW_NUMBER()OVER (PARTITION BY job_title ORDER BY AVG(Salary) DESC)as R
FROM Salary
GROUP BY job_title, work_year) As t
WHERE R=1
--------------------------------------------------------------------------------
/*TASK-10
Percentage of employment types for different job titles:
Calculate the percentage of full-time and part-time employees for each job title.*/

SELECT job_title,
SUM(CASE WHEN employment_type = 'FT' THEN 1	ELSE 0 	END)*100/COUNT(*) AS 'FT %',
SUM(CASE WHEN employment_type = 'PT' THEN 1 ELSE 0 END)*100/COUNT(*) AS 'PT %',
SUM(CASE WHEN employment_type = 'CT' THEN 1 ELSE 0 END)*100/COUNT(*) AS 'CT %',
SUM(CASE WHEN employment_type = 'FL' THEN 1 ELSE 0 END)*100/COUNT(*) AS 'FL %'
FROM Salary
GROUP BY job_title;
--------------------------------------------------------------------------------

/*TASK-11
COUNTRIES OFFERING FULL REMOTE WORK FOR MANAGERS WITH SALARIES OVER $90,000:
FIND COUNTRIES WHERE MANAGERS EARN MORE THAN $90,000 AND WORK FULLY REMOTELY. */

SELECT DISTINCT(company_location) FROM Salary
WHERE Salary>90000 AND remote_ratio=100 AND job_title LIKE '%Manager'
--------------------------------------------------------------------------------
/*TASK-12
Top 5 countries with the most large companies:
 Identify which countries have the highest number of large companies. */

SELECT TOP(5) company_location,
COUNT(company_size)As 'total  Large Company'
from Salary
WHERE company_size='L'
GROUP BY company_location
ORDER BY [total  Large Company]DESC
--------------------------------------------------------------------------------
/*TASK-13
Percentage of employees with fully remote roles earning more than $100,000:
Calculate the percentage of fully remote employees earning more than $100,000 */

 SELECT 
 SUM(CASE WHEN employment_type='FT' 
 AND  remote_ratio=100 AND salary>100000 THEN 1 ELSE 0 END)*100/Count(*) As'%'
 FROM Salary
 --------------------------------------------------------------------------------
/*TASK-14
Locations where entry-level average salaries exceed market average for entry level:
 Task: Identify locations where entrylevel salaries surpass the market average.*/

 SELECT a.company_location, a.experience_level,
 ROUND(AVG(a.Salary),2)As' mkt Avg Salary',
 ROUND(AVG (b. salary),2) As 'Entry Level Avg Salary'
  FROM Salary a JOIN Salary b ON a.company_location=b.company_location
  AND b.experience_level='EN'
 GROUP BY  a.company_location, a.experience_level
 HAVING  AVG (b. salary)> AVG(a.Salary)
--------------------------------------------------------------------------------
 /*TASK-15
 Countries paying the maximum average salary for each job title:
 For each job title, identify which country pays the highest average salary.*/

 SELECT company_location,job_title, Avg_Salary
 FROM (SELECT company_location, job_title, AVG(Salary)As'Avg_Salary',
 ROW_NUMBER()OVER(PARTITION BY job_title ORDER BY  AVG(Salary) DESC) AS RN
 FROM Salary GROUP BY company_location, job_title )AS t
 WHERE RN=1
--------------------------------------------------------------------------------
/*TASK-16
Countries with sustained salary growth over three years:
Identify countries with consistent salary growth over the past three years.*/

SELECT  
t2023.company_location,
ROUND(AVG(t2023.salary),2) as'2023 Salary',
ROUND(AVG(t2024.Salary),2) as '2024 Salary',
ROUND(AVG(t2022.Salary),2) as '2022 Salary'
FROM Salary t2023
JOIN Salary t2024 ON t2023.company_location=t2024.company_location
AND t2023.work_year=2023
AND t2024.work_year=2024 JOIN Salary t2022 ON t2023.company_location=t2022.company_location
AND t2022.work_year=2022
WHERE t2024.salary>t2023.salary AND t2023.salary>t2022.salary
GROUP BY t2023.company_location
--------------------------------------------------------------------------------
/*TASK-17
PERCENTAGE OF FULLY REMOTE WORK BY EXPERIENCE LEVEL (2021 VS 2024):
TASK: COMPARE THE ADOPTION OF FULLY REMOTE WORK ACROSS EXPERIENCE LEVELS BETWEEN 2021
AND 2024. */
SELECT experience_level,
SUM(CASE WHEN Work_year = 2021 THEN 1 ELSE 0 END) AS '2021_emp_count',
SUM(CASE WHEN Work_year = 2024 THEN 1 ELSE 0 END) AS '2024_emp_count',
ROUND(SUM(CASE WHEN Work_year = 2024 THEN 1 ELSE 0 END)-SUM(CASE WHEN Work_year = 2021
THEN 1 ELSE 0 END),0) AS 'Adoption difference'
FROM Salary
WHERE remote_ratio=100
GROUP BY experience_level
--------------------------------------------------------------------------------
/*TASK-18Average salary increase percentage by experience level and job title (2023 to 2024):Task: Calculate the average salary increase for each experience level and job title. */SELECT a.experience_level, a.job_title,ROUND(AVG(a.salary),0)AS '2023 avg salary',ROUND(AVG (b.salary),0)AS '2024 avg salary',ROUND(AVG(b.salary)*100/AVG(a.salary)-100,0) AS '% increse'FROM Salary a JOIN Salary b ON a.experience_level=b.experience_level AND a.work_year=2023 AND b.work_year=2024GROUP BY a.experience_level, a.job_title--------------------------------------------------------------------------------++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
                   THANK YOU
++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++








