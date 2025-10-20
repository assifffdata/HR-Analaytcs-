-- Inspect full dataset
select * from HRDataset;


-- Termination rate by department
select Department,
    COUNT(CASE WHEN Termd = 1 THEN EmpID END) AS TerminatedCount,
    COUNT(EmpID) AS TotalCount,
    ROUND(
        COUNT(CASE WHEN Termd = 1 THEN EmpID END) * 100.0 / COUNT(EmpID),
        2
    ) AS TerminationRatePercent
from HRDataset
group by Department;


-- Average tenure of terminated employees by department
select Department,Termd,
AVG(DATEDIFF(YEAR,DateofHire,DateofTermination)) as tenured_year
from HRDataset
group by Department,Termd
having Termd=1;


-- Salary distribution categories (low/mid/high) and share of employees
select
case
when Salary<50000 then 'low salary'
when Salary between 50000 and 100000 then 'mid salary'
else 'high salary'
end as salary_category,
count(EmpID) as count_salary_group,
round(COUNT(EmpID)*100.0 / (select count(*) from HRDataset),2) as percent_count_salary_group
from HRDataset
group by case
when Salary<50000 then 'low salary'
when Salary between 50000 and 100000 then 'mid salary'
else 'high salary'
end
order by count_salary_group DESC;


-- Salary category share among recently hired and terminated employees
select case
when Salary<50000 then 'low salary'
when Salary between 50000 and 100000 then 'mid salary'
else 'high salary'
end as salary_category,
count(EmpID) as count_salary_group,
count(EmpID)*100/(select count(*) from HRDataset where Termd=1 and DateofHire > '2013-01-01') as percent_salary_group
from HRDataset
WHERE DateofHire > '2013-01-01'and Termd=1
group by case
when Salary<50000 then 'low salary'
when Salary between 50000 and 100000 then 'mid salary'
else 'high salary'
end;


-- Average tenure by gender
SELECT 
    Sex,
	AVG(DATEDIFF(YEAR,DateofHire,ISNULL(DateOfTermination, GETDATE()))) as avg_tendure_year
FROM HRDataset
group by Sex;


-- Average tenure by department for terminations after 2015
SELECT 
    Department,
	AVG(DATEDIFF(YEAR,DateofHire,DateofTermination)) as avg_tendure_year
FROM HRDataset
where DateofTermination > '2015-01-01'
group by Department;


-- Salary variability by position (standard deviation)
select Position,
round(STDEV(Salary),2) as position_standart_deviation
from HRDataset
group by Position;


-- Manager termination impact (turnover count by manager)
select ManagerName ,
COUNT(EmpID) as turnoved_count_manager
from HRDataset
where Termd=1
group by ManagerName
order by turnoved_count_manager desc;


-- Age variance by department
select Department ,
VAR(DATEDIFF(YEAR,DOB,GETDATE())) as age_variance
from HRDataset
group by Department
order by age_variance desc;


-- Recruitment source effectiveness (% of hired employees by source)
select RecruitmentSource,
COUNT(EmpID) as recuirment_employee_count,
Cast(Round(COUNT(EmpID)*100.0 / (select count(*) from HRDataset),2)as decimal(5,2)) as recuirment_employee_percent
from HRDataset
group by RecruitmentSource;


-- High performers with low engagement by department
select Department,
Count(*) as employee_count
from HRDataset
where PerformanceScore='Exceeds' and EngagementSurvey<=4
group by Department;


-- Employees with special projects but low satisfaction
select Department,
Count(*) as employee_count
from HRDataset
where SpecialProjectsCount>=2 and EmpSatisfaction<=3
group by Department;


-- Absenteeism risk candidates (high absence)
select Employee_Name,Department,Position 
from HRDataset
where Absences>3
order by Department,Position;


-- Average salary, engagement and satisfaction by department
select Department,
AVG(Salary) as avg_salary,
AVG(EngagementSurvey) as engagemnt_survey_score,
AVG(EmpSatisfaction) as satisfication_score
from HRDataset
group by Department;


-- Flight risk scoring (risk score ≥ 2)
SELECT *
FROM (
    SELECT
        Employee_Name,
        (
            CASE WHEN DATEDIFF(YEAR, DateOfHire, ISNULL(DateOfTermination, GETDATE())) < 1 THEN 1 ELSE 0 END +
            CASE WHEN EmpSatisfaction <= 2 THEN 1 ELSE 0 END +
            CASE WHEN EngagementSurvey <= 2 THEN 1 ELSE 0 END +
            CASE WHEN SpecialProjectsCount = 0 THEN 1 ELSE 0 END
        ) AS RiskScore
    FROM HRDataset
) AS t
WHERE t.RiskScore >= 2;
