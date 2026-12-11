-- FULL CODE - FINAL

-- 1. SCHEMAS
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS clean_data;

-- 2. STAGING - HR_DATA
DROP TABLE IF EXISTS staging.attendance_data;
DROP TABLE IF EXISTS staging.hr_data;

CREATE TABLE staging.hr_data (
    Age INT,
    Attrition VARCHAR(10),
    BusinessTravel VARCHAR(50),
    DailyRate INT,
    Department VARCHAR(100),
    EducationField VARCHAR(100),
    "EmployeeNumber" INT PRIMARY KEY,
    Gender VARCHAR(20),
    HourlyRate INT,
    JobRole VARCHAR(100),
    MaritalStatus VARCHAR(20),
    MonthlyIncome INT,
    MonthlyRate INT,
    NumCompaniesWorked INT,
    OverTime VARCHAR(10),
    PercentSalaryHike INT,
    TotalWorkingYears INT,
    TrainingTimesLastYear INT,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT,
    "Education Level" VARCHAR(50),
    Distancefromhome VARCHAR(20),
    Job_Involvement VARCHAR(50),
    Job_Level VARCHAR(50),
    Envirinment_Satisfication VARCHAR(50),
    Job_Satisfication VARCHAR(50),
    Performance_Rating VARCHAR(50),
    Stock_OptionLevel VARCHAR(50),
    Relationship_Satisfication VARCHAR(50),
    WorkLife_Balance VARCHAR(50),
    Hire_Date DATE,
    Exit_Date DATE,
    Exit_Reason VARCHAR(100)
);


DROP TABLE IF EXISTS staging.attendance_data;

CREATE TABLE staging.attendance_data (
    "EmployeeNumber" INT,
    Month VARCHAR(20),
    Department VARCHAR(100),
    JobRole VARCHAR(100),
    Working_Days INT,
    Days_Present INT,
    Paid_Leave INT,
    Sick_Leave INT,
    Unauthorized_Absent INT,
    Late_Arrivals INT,
    Overtime_Hours NUMERIC(10,2),
    Total_Absent INT,
    "Attendance_%" NUMERIC(10,4),
    PRIMARY KEY ("EmployeeNumber", Month)
);


ALTER TABLE staging.attendance_data 
ALTER COLUMN "Attendance_%" TYPE VARCHAR(20);

-- 4. CLEAN_DATA - HR_DATA
DROP TABLE IF EXISTS clean_data.attendance_data;
DROP TABLE IF EXISTS clean_data.hr_data;

CREATE TABLE clean_data.hr_data (
    "EmployeeNumber" BIGINT PRIMARY KEY,
    Age INT,
    Attrition VARCHAR(10),
    BusinessTravel VARCHAR(50),
    DailyRate INT,
    Department VARCHAR(100),
    EducationField VARCHAR(100),
    Gender VARCHAR(20),
    HourlyRate INT,
    JobRole VARCHAR(100),
    MaritalStatus VARCHAR(20),
    MonthlyIncome INT,
    MonthlyRate INT,
    NumCompaniesWorked INT,
    OverTime VARCHAR(10),
    PercentSalaryHike INT,
    TotalWorkingYears INT,
    TrainingTimesLastYear INT,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT,
    Education_Level INT,
    Distance_From_Home INT,
    Job_Involvement INT,
    Job_Level INT,
    Environment_Satisfaction INT,
    Job_Satisfaction INT,
    Performance_Rating INT,
    Stock_Option_Level INT,
    Relationship_Satisfaction INT,
    WorkLife_Balance INT,
    Hire_Date DATE,
    Exit_Date DATE,
    Exit_Reason VARCHAR(100)
);

-- 5. CLEAN_DATA - ATTENDANCE
CREATE TABLE clean_data.attendance_data (
    "EmployeeNumber" BIGINT,
    Month VARCHAR(20),
    Working_Days INT,
    Days_Present INT,
    Paid_Leave INT,
    Sick_Leave INT,
    Unauthorized_Absent INT,
    Late_Arrivals INT,
    Overtime_Hours NUMERIC(10,2),
    Total_Absent INT,
    Attendance_Percent NUMERIC(10,2),
    PRIMARY KEY ("EmployeeNumber", Month)
);

-- 6. CLEAN DATA RELATIONSHIP ONLY
ALTER TABLE clean_data.hr_data
ALTER COLUMN "EmployeeNumber" TYPE BIGINT;

ALTER TABLE clean_data.attendance_data
ALTER COLUMN "EmployeeNumber" TYPE BIGINT;

ALTER TABLE clean_data.hr_data
ADD PRIMARY KEY ("EmployeeNumber");

ALTER TABLE clean_data.attendance_data
ADD CONSTRAINT fk_clean_attendance_hr
FOREIGN KEY ("EmployeeNumber")
REFERENCES clean_data.hr_data ("EmployeeNumber");




-- 1. Monthly Income by Department & JobRole
CREATE OR REPLACE VIEW clean_data.monthly_income AS
SELECT 
    department,
    jobrole,
    COUNT(*) AS employee_count,
    ROUND(AVG(monthlyincome), 2) AS average_monthly_income,
    MIN(monthlyincome) AS minimum_income,
    MAX(monthlyincome) AS maximum_income,
    ROUND(SUM(monthlyincome), 2) AS total_monthly_income
FROM clean_data.hr_data
GROUP BY department, jobrole
ORDER BY ROUND(AVG(monthlyincome), 2) DESC;

-- 2. Total Attrition Summary
CREATE OR REPLACE VIEW clean_data.total_attrition AS
SELECT 
    COUNT(*) AS total_employees,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) AS attrited_employees,
    SUM(CASE WHEN attrition = 'No' THEN 1 ELSE 0 END) AS active_employees,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attrition_rate_percent
FROM clean_data.hr_data;

-- 3. Exit Reasons Analysis
CREATE OR REPLACE VIEW clean_data.vw_exit_reasons AS
SELECT 
    exit_reason,
    COUNT(*) AS employee_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM clean_data.hr_data WHERE attrition = 'Yes'), 2) AS percentage
FROM clean_data.hr_data
WHERE attrition = 'Yes'
GROUP BY exit_reason
ORDER BY employee_count DESC;

-- 4. Monthly Attendance Analysis
CREATE OR REPLACE VIEW clean_data.vw_monthly_attendance_analysis AS
SELECT 
    a.month,
    a.department,
    a.jobrole,
    COUNT(*) AS total_records,
    ROUND(AVG(a."attendance_%")::numeric, 2) AS avg_attendance_percent,
    ROUND(AVG(a.days_present)::numeric, 2) AS avg_days_present,
    SUM(a.total_absent) AS total_absent_days,
    ROUND(AVG(a.overtime_hours)::numeric, 2) AS avg_overtime_hours
FROM clean_data.attendance_data a
GROUP BY a.month, a.department, a.jobrole
ORDER BY a.month, avg_attendance_percent DESC;



