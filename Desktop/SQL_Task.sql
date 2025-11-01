CREATE TABLE Employees (
   
    EmployeeId int not null PRIMARY KEY,

    EmployeeName VARCHAR(100) NOT NULL,
    DepartmentID int NULL,
    Salary DECIMAL(10, 2) NOT NULL,
    JoiningDate DATE NOT NULL
);
DROP TABLE dbo.Employees;

ALTER TABLE Employees
ALTER COLUMN DepartmentID INT NULL;

INSERT INTO Employees (EmployeeId, EmployeeName, DepartmentID, Salary, JoiningDate) VALUES
(101, 'Kamal', 1, 85000, '2020-05-15');

INSERT INTO Employees (EmployeeId, EmployeeName, DepartmentID, Salary, JoiningDate) VALUES
(102, 'Rahim', 2, 50000, '2019-11-01');

INSERT INTO Employees (EmployeeId, EmployeeName, DepartmentID, Salary, JoiningDate) VALUES
(103, 'Peter', 1, 55000, '2022-01-20');

INSERT INTO Employees (EmployeeId, EmployeeName, DepartmentID, Salary, JoiningDate) VALUES
(104, 'Ahan', 3, 90000, '2018-08-10');

INSERT INTO Employees (EmployeeId, EmployeeName, DepartmentID, Salary, JoiningDate) VALUES
(105, 'Eva', 4, 70000, '2023-04-25');

INSERT INTO Employees (EmployeeId, EmployeeName, DepartmentID, Salary, JoiningDate) VALUES
(106, 'Ray', 1, 250000, '2024-04-25');
INSERT INTO Employees (EmployeeId, EmployeeName, DepartmentID, Salary, JoiningDate) VALUES
(107, 'Ratul', 0, 150000, '2025-04-25');

INSERT INTO Employees (EmployeeId, EmployeeName, Salary, JoiningDate) VALUES
(108, 'Subrata', 10000, '2025-05-25');

Select * from Employees;
-- Drop from Employees;

--3 Write queries to filter employees by salary, joining date, or department.


SELECT e.EmployeeName, e.Salary,e.JoiningDate, d.DepartmentName
FROM Employees e
LEFT JOIN Department d ON e.DepartmentID = d.Id;

--Update salary of employees in the IT department by 10%.

UPDATE e
SET Salary = e.Salary * 1.10 -- Update the Salary by 10%
FROM Employees e             
INNER JOIN Department d      
    ON e.DepartmentID = d.Id
WHERE
    D.DepartmentName = 'ICT';

-- 5 Delete employees from the HR department.

DELETE e                 
FROM Employees e        
INNER JOIN Department d   
    ON e.DepartmentID = d.Id 
WHERE
    d.DepartmentName = 'HR'; 



--1 Find total employees and average salary per department.

SELECT d.DepartmentName, COUNT(e.EmployeeID) AS TotalEmployees, AVG(e.Salary) AS AverageSalary                 
    
FROM Employees e  INNER JOIN Department d ON e.DepartmentID = d.Id
GROUP BY d.DepartmentName;
    


--2 Find highest, lowest, and 2nd highest salary (using subquery).
SELECT MAX(Salary) MaxSalary, MIN(Salary) MinSalary From Employees;

SELECT
    MAX(Salary) SecondHighestSalary
FROM
    Employees
WHERE
    Salary < (SELECT MAX(Salary) FROM Employees);

--3 Use string functions (UPPER, SUBSTRING) and date functions (YEAR, DATEDIFF).

Select EmployeeId, UPPER(EmployeeName) FullName, YEAR(JoiningDate) joinDate from Employees;

Select SUBSTRING(DepartmentName, 1, 2) dept from Department;

  -- 4 Display employees who joined this year and calculate their experience.

Select e.EmployeeName, isnull(e.EmployeeName,'Not found') from Employees e
where YEAR(E.JoiningDate) = YEAR(GETDATE());

SELECT
    EmployeeName,
    JoiningDate,
    GETDATE() AS CurrentDate,
    -- 1. Calculate the difference in years
    DATEDIFF(year, JoiningDate, GETDATE()) Experience
FROM
    Employees;



-- Create a Departments table and perform different JOINs (INNER, LEFT, RIGHT, FULL)
CREATE TABLE Department (
   
    Id int not null PRIMARY KEY,

    DepartmentName VARCHAR(100),
    [Location] varchar(100)
);


INSERT INTO Department (Id,DepartmentName, [Location]) VALUES
(1, 'Sales', 'Dhaka');
INSERT INTO Department (Id,DepartmentName, [Location]) VALUES
(2, 'ICT', 'Cumilla');
INSERT INTO Department (Id,DepartmentName, [Location]) VALUES
(3, 'HR', 'Dhaka');
INSERT INTO Department (Id,DepartmentName, [Location]) VALUES
(4, 'Sales', 'Dhaka');

Select * from Department;

-- INNER JOIN → Show employees with department names.

SELECT e.EmployeeName, d.DepartmentName
FROM Employees e
INNER JOIN Department d ON e.DepartmentID = d.Id;

-- Find employees whose salary is above department average.
Select e.EmployeeName FROM Employees e
left join Department d on e.DepartmentID = d.Id
where e.salary > (select AVG(e2.Salary) from  Employees e2 where e2.DepartmentID = e.DepartmentID);


Select * from Employees;

--5 Find departments with no employees.

SELECT d.Id, d.DepartmentName
FROM Department d
LEFT JOIN Employees e ON d.Id = e.DepartmentID
WHERE e.DepartmentID IS NULL;

-- 2.LEFT JOIN → Show all employees including unassigned ones.
SELECT e.EmployeeId,
       e.EmployeeName,
       d.DepartmentName
FROM Employees e
LEFT JOIN Department d ON e.DepartmentID = d.Id;


-- 3. RIGHT JOIN → Show all departments including those with no employees.

SELECT d.Id, d.DepartmentName, e.EmployeeName
FROM Employees e
RIGHT JOIN Department d ON e.DepartmentID = d.Id;


--Part 5 : 3 Find departments where total salary > 200,000.
SELECT d.Id, d.DepartmentName, SUM(e.Salary) AS TotalSalary
FROM Department d
JOIN Employees e ON e.DepartmentID = d.Id
GROUP BY d.Id, d.DepartmentName
HAVING SUM(e.Salary) > 200000;

-- Find employees who joined in the same month (any year).
select e.EmployeeName from Employees e
where month(e.JoiningDate) in  (select month(e2.JoiningDate) from Employees e2  GROUP BY MONTH(e2.JoiningDate)
HAVING COUNT(*) > 1

);


select * from Employees;

-- part 5: 5 List employees with no department assigned
SELECT EmployeeId,
       EmployeeName,
       Salary
FROM Employees
WHERE DepartmentID IS NULL;



-- Create a Stored Procedure that accepts department name and returns employees.
CREATE OR ALTER PROCEDURE SelectAllEmployee
AS
SELECT e.EmployeeName, d.DepartmentName FROM Employees e INNER JOIN Department d ON e.DepartmentID = d.Id;

EXEC SelectAllEmployee;

-- 2 Create a Function to calculate annual salary (monthly * 12)
CREATE FUNCTION dbo.GetAnnualSalary (@MonthlySalary DECIMAL(18,2))
RETURNS DECIMAL(18,2)
AS
BEGIN
    RETURN @MonthlySalary * 12
END

SELECT e.EmployeeName, e.Salary,dbo.GetAnnualSalary(e.Salary) AS AnnualSalary
FROM Employees e
WHERE EmployeeName = 'Eva';

 -- Create a Procedure to increase salary by percentage for a department.
CREATE PROCEDURE dbo.IncreaseSalaryByDepartment @DepartmentId INT,@PercentageIncrease DECIMAL(5,2)   
AS
BEGIN
    UPDATE Employees
    SET Salary = Salary + (Salary * (@PercentageIncrease / 100))
    WHERE DepartmentId = @DepartmentId
END

EXEC dbo.IncreaseSalaryByDepartment 
     @DepartmentId = 3, 
     @PercentageIncrease = 5;

