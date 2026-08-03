/*create database KhazarSIMS;
go
use KhazarSIMS;
go 
*/
create schema Core;
go
create schema Academic;
go
create schema Operations;
go

--creating tables
--1
create table Core.Roles(
RoleID int identity(1,1) primary key,
RoleName nvarchar(50) not null unique
);
--2
create table	Core.Users(
UserID int identity(1,1) primary key,
FirstName nvarchar(50) not null,
LastName nvarchar(50) not null,
Email nvarchar(100) not null unique,
RoleID int foreign key references Core.Roles(RoleID)
);
--3
create table Academic.Students(
StudentID int identity(1,1) primary key,
UserID int unique foreign key references Core.Users(UserID),
Major nvarchar(100) not null,
EnrollmentYear int not null
);
--4
create table Academic.Teachers(
TeacherID int identity(1,1) primary key,
UserID int unique foreign key references Core.Users(UserID),
Department nvarchar(100) not null
);
--5
create table Academic.Courses(
CourseID int identity(1,1) primary key,
CourseName nvarchar(100) not null,
Credits int not null check (Credits > 0)
);
--6
create table Academic.Sections(
SectionID int identity(1,1) primary key,
CourseID int unique foreign key references Academic.Courses(CourseID),
TeacherID int foreign key references Academic.Teachers(TeacherID),
Semester nvarchar(20) not null
);
--7
create table Academic.Enrollments(
EnrollmentID int identity(1,1) primary key,
StudentID int foreign key references Academic.Students(StudentID),
SectionID int foreign key references Academic.Sections(SectionID),
Grade int check (Grade >= 0 and Grade <= 100)
);
--8
create table Operations.Attendance(
AttendanceID int identity(1,1) primary key,
StudentID int foreign key references Academic.Students(StudentID),
SectionID int foreign key references Academic.Sections(SectionID),
AttendanceDate date not null,
Status nvarchar(10) not null check (Status in (N'Present',N'Absent'))
);
go


USE KhazarSIMS;
GO

-- 1. Rolların daxil edilməsi
INSERT INTO Core.Roles (RoleName) VALUES 
(N'Admin'), 
(N'Teacher'), 
(N'Student');

-- 2. İstifadəçilərin daxil edilməsi (Admin, Müəllimlər və Tələbələr)
INSERT INTO	Core.Users (FirstName, LastName, Email, RoleID) VALUES
-- Admin
(N'Elnur', N'Qasımov', 'eqasimov@khazar.org', 1),
-- Müəllimlər (RoleID = 2)
(N'Anar', N'Rüstəmov', 'arustamov@khazar.org', 2),
(N'Leyla', N'Məmmədova', 'lmammadova@khazar.org', 2),
(N'Ramil', N'Əliyev', 'raliyev@khazar.org', 2),
-- Tələbələr (RoleID = 3)
(N'Əli', N'Həsənov', 'ahasanov@contact.kiu.edu.az', 3),
(N'Aysel', N'Məmmədli', 'amammadli@contact.kiu.edu.az', 3),
(N'Murad', N'Kərimov', 'mkerimov@contact.kiu.edu.az', 3),
(N'Fidan', N'Hüseynova', 'fhuseynova@contact.kiu.edu.az', 3),
(N'Kənan', N'Süleymanov', 'ksuleymanov@contact.kiu.edu.az', 3),
(N'Lalə', N'İbrahimova', 'librahimova@contact.kiu.edu.az', 3);

-- 3. Müəllim profillərinin bağlanması (Users cədvəlindəki ID-lərə əsasən)
INSERT INTO Academic.Teachers (UserID, Department) VALUES
(2, N'Computer Science'),  -- Anar Rüstəmov
(3, N'Data Science'),      -- Leyla Məmmədova
(4, N'Mathematics');       -- Ramil Əliyev

-- 4. Tələbə profillərinin bağlanması
INSERT INTO Academic.Students (UserID, Major, EnrollmentYear) VALUES
(5, N'Data Science', 2024),      -- Əli
(6, N'Data Science', 2024),      -- Aysel
(7, N'Computer Science', 2025),  -- Murad
(8, N'Computer Science', 2025),  -- Fidan
(9, N'Data Science', 2025),      -- Kənan
(10, N'Computer Science', 2024); -- Lalə

-- 5. Fənlərin (Courses) daxil edilməsi
INSERT INTO Academic.Courses (CourseName, Credits) VALUES
(N'Introduction to SQL', 6),
(N'Machine Learning Basics', 6),
(N'Linear Algebra', 4);

-- 6. Fənn Bölmələrinin (Sections) qurulması (2026-Spring semestri üçün)
INSERT INTO Academic.Sections (CourseID, TeacherID, Semester) VALUES
(1, 1, N'2026-Spring'), -- SQL - Anar müəllim
(2, 2, N'2026-Spring'), -- ML - Leyla xanım
(3, 3, N'2026-Spring'); -- Riyaziyyat - Ramil müəllim

-- 7. Qeydiyyatlar və Qiymətlər (Enrollments)
-- Portfolioda analiz üçün bəzi tələbələri yüksək, bəzilərini kəsilmə həddində (51-dən aşağı) yazırıq.
INSERT INTO Academic.Enrollments (StudentID, SectionID, Grade) VALUES
-- SQL Dərsi üzrə qiymətlər
(1, 1, 95), -- Əli (Əlaçı)
(2, 1, 88), -- Aysel
(3, 1, 45), -- Murad (Kəsildi)
(4, 1, 72), -- Fidan
(5, 1, 55), -- Kənan (Limitdə keçdi)
(6, 1, 91), -- Lalə

-- Machine Learning Dərsi üzrə qiymətlər
(1, 2, 92), -- Əli
(2, 2, 96), -- Aysel (İxtisas birinciliyinə oynayır)
(5, 2, 48), -- Kənan (Kəsildi)

-- Linear Algebra Dərsi üzrə qiymətlər
(3, 3, 60), -- Murad
(4, 3, 85), -- Fidan
(6, 3, 40); -- Lalə (Kəsildi)

INSERT INTO Operations.Attendance (StudentID, SectionID, AttendanceDate, Status) VALUES
-- Əli (Əlaçı tələbəmiz - dərsləri buraxmır)
(1, 1, '2026-02-15', N'Present'),
(1, 1, '2026-02-22', N'Present'),
(1, 1, '2026-03-01', N'Present'),
(1, 2, '2026-02-16', N'Present'),
(1, 2, '2026-02-23', N'Present'),

-- Murad (SQL-dən kəsilən tələbəmiz - dərslərin çoxuna gəlməyib)
(3, 1, '2026-02-15', N'Absent'),
(3, 1, '2026-02-22', N'Absent'),
(3, 1, '2026-03-01', N'Absent'),
(3, 3, '2026-02-17', N'Present'),

-- Kənan (ML dərsinin qayıb limiti aşan tələbəsi)
(5, 2, '2026-02-16', N'Absent'),
(5, 2, '2026-02-23', N'Absent'),
(5, 2, '2026-03-02', N'Absent'),
(5, 1, '2026-02-15', N'Present'),

-- Lalə (Riyaziyyatdan çətinlik çəkənlərdən)
(6, 3, '2026-02-17', N'Present'),
(6, 3, '2026-02-24', N'Absent'),
(6, 3, '2026-03-03', N'Absent'),
(6, 1, '2026-02-15', N'Present');


--A
USE KhazarSIMS;
GO


with StudentGPA AS(
 select 
 s.StudentID,
 u.FirstName + ' ' + u.LastName as StudentName,
 s.Major, 
 avg(Cast(e.Grade as float)) as avgGrade 
 from Academic.Students s  
 join Core.Users u on s.UserID = u.UserID 
 join Academic.Enrollments e on s.StudentID = e.StudentID 
 group by s.StudentID, u.FirstName,u.LastName,s.Major 
)
SELECT 
    StudentName,
    Major,
    ROUND(AvgGrade, 2) AS OverallGPA,
    DENSE_RANK() OVER (
        PARTITION BY Major 
        ORDER BY AvgGrade DESC
    ) AS RankInMajor
FROM StudentGPA;


--A2
with AttendanceStats as(
select 
StudentID,
ROUND( Sum(
Case when Status = 'Present' then 1 else 0 end) * 100.0/count(*),
2) as AttendanceRate from Operations.Attendance group by StudentID
),
LatestSemesterGrades as (
select 
e.StudentID,
sec.Semester,
avg(cast(e.Grade as float)) as SemesterGPA,
ROW_NUMBER() over(
PARTITION BY e.StudentID
order by sec.Semester desc) as SemesterRank
from Academic.Enrollments e join
Academic.Sections sec on e.SectionID= sec.SectionID
group by e.StudentID,sec.Semester
)
select  
s.StudentID,
u.FirstName + ' ' + u.LastName as StudentName,
s.Major,
ls.Semester as LatestSemester,
ROUND(ls.SemesterGPA, 2) as LatestSemesterGPA,
att.AttendanceRate,
 case
WHEN att.AttendanceRate < 60 AND ls.SemesterGPA < 50 then 'Critical Risk'
else 'Academic Risk'
end as RiskStatus
from Academic.Students s
join Core.Users u ON s.UserID = u.UserID
join AttendanceStats att ON s.StudentID = att.StudentID
join LatestSemesterGrades ls ON s.StudentID = ls.StudentID and ls.SemesterRank = 1
where att.AttendanceRate < 75.0 
  and ls.SemesterGPA < 60.0;

--A3
with SemesterGPA as (
select 
e.StudentID,
sec.Semester,
ROUND(avg(cast(e.Grade as float)), 2) as CurrentSemesterGPA
from Academic.Enrollments e 
join Academic.Sections sec on
e.SectionID = sec.SectionID
group by e.StudentID,sec.Semester
),
GPAWITHLag AS(
SELECT 
 StudentID,
 Semester,
 CurrentSemesterGPA,
 LAG(CurrentSemesterGPA) over(
 partition by StudentID
 order by Semester asc
 ) as PreviousSemesterGPA
 from SemesterGPA
 )
 select
 s.StudentID,
 u.FirstName + ' ' + u.LastName as StudentName,
 s.Major,
 g.Semester as CurrentSemester,
 g.PreviousSemesterGPA,
 g.CurrentSemesterGPA,
 ROUND(g.CurrentSemesterGPA - g.PreviousSemesterGPA, 2) as GPADifference,
 case
 when (g.PreviousSemesterGPA - g.CurrentSemesterGPA) >= 15 then 'Severe Drop'
  when (g.PreviousSemesterGPA - g.CurrentSemesterGPA) > 0  then 'Slight Drop'
  when (g.CurrentSemesterGPA - g.PreviousSemesterGPA) > 0  then 'Improved'
  else 'no change'
  end as PerformanceTrend
  from GPAWITHLag g join
  Academic.Students s on s.StudentID = g.StudentID
  join Core.Users u on u.UserID = s.UserID
  where g.PreviousSemesterGPA is not null 
  order by GPADifference asc;

  --A4
  create table Operations.Payments(
  PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    StudentID INT FOREIGN KEY REFERENCES Academic.Students(StudentID),
    AmountPaid DECIMAL(10, 2) NOT NULL,
    DueDate DATE NOT NULL,
    PaymentDate DATE NULL 
);
  
with UnpaidBalances as(
select 
p.StudentID,
p.AmountPaid,
p.DueDate,
p.PaymentDate,
DATEDIFF(Day,p.DueDate,GETDATE()) as DaysOverdue
from Operations.Payments p
WHERE p.PaymentDate IS NULL AND p.DueDate < GETDATE()
)
SELECT 
    s.StudentID,
    u.FirstName + ' ' + u.LastName AS StudentName,
    s.Major,
    ub.DueDate,
    ub.AmountPaid AS PendingAmount,
    ub.DaysOverdue,
    Case
    WHEN ub.DaysOverdue between 1 and 30 THEN '1-30 Days Overdue'
    WHEN ub.DaysOverdue BETWEEN 31 AND 60 THEN '31-60 Days Overdue'
    WHEN ub.DaysOverdue > 60 THEN '60+ Days Overdue (Critical)'
        ELSE 'On Time'
    END AS DebtCategory
from UnpaidBalances ub 
join Academic.Students s on s.StudentID = ub.StudentID
join Core.Users u on u.UserID = s.UserID
ORDER BY ub.DaysOverdue desc;

--A5
Use KhazarSIMS;
go
with RunnigTotalRevenue as(
select 
YEAR(p.PaymentDate) as PaymentYear,
MONTH(p.PaymentDate) as PaymentMonth,
SUM(p.AmountPaid) as TotalMonthlyAmount
from Operations.Payments p 
where p.PaymentDate is not null
group by YEAR(p.PaymentDate),MONTH(p.PaymentDate)
)
select 
PaymentYear,
PaymentMonth,
TotalMonthlyAmount,
Sum(TotalMonthlyAmount) over(order by PaymentYear,PaymentMonth)
from RunnigTotalRevenue 
order by PaymentYear,PaymentMonth;


--A6
select 
c.CourseName,
count(e.EnrollmentID) as StudentsCount,
avg(cast(e.grade as float)) as AvgGrade,
sum(case when e.grade  < 51 then 1 else 0 end) as failstudents,
round((sum(case when  e.grade  < 51 then 1 else 0 end)* 100.0) / COUNT(*), 2) as failRatePercentage
from Academic.Courses c 
join Academic.Sections sec on sec.CourseID = c.CourseID
join Academic.Enrollments e on e.SectionID = sec.SectionID
group by c.CourseName;


--A7
select
u.FirstName + ' ' + u.LastName as TeacherName,
t.Department as Department,
count(Distinct(sec.SectionID)) AS TotalSections, 
count(distinct(e.StudentID)) as TotalStudents,
ROUND(AVG(CAST(e.Grade as float)),2) as AvgGrade
 from
Core.Users u join
Academic.Teachers t on t.UserID = u.UserID
join Academic.Sections sec on sec.TeacherID = t.TeacherID
join Academic.Enrollments e on e.SectionID = sec.SectionID
group by u.FirstName,u.LastName,t.Department;


--A8
go
CREATE VIEW Academic.vw_PowerBI_Student_360 AS
WITH AttendanceCTE AS (
select 
StudentID,
ROUND(SUM(CASE WHEN Status = N'Present' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS AttendanceRate
from Operations.Attendance
group by StudentID
),
GPACTE as(
select 
StudentID,
ROUND(AVG(CAST(Grade AS float)), 2) AS OverallGPA,
COUNT(EnrollmentID) AS TotalCourses
from Academic.Enrollments
group by StudentID
)
SELECT 
s.StudentID,
u.FirstName + ' ' + u.LastName AS StudentName,
s.Major,
s.EnrollmentYear,
COALESCE(g.OverallGPA, 0) AS OverallGPA,
COALESCE(g.TotalCourses, 0) AS TotalCourses,
COALESCE(a.AttendanceRate, 0) AS AttendanceRate,
CASE 
 WHEN COALESCE(a.AttendanceRate, 0) < 75 OR COALESCE(g.OverallGPA, 0) < 50 THEN 'At-Risk'
ELSE 'Good Standing'
END AS StudentStatus
FROM Academic.Students s
JOIN Core.Users u ON s.UserID = u.UserID
LEFT JOIN AttendanceCTE a ON s.StudentID = a.StudentID
LEFT JOIN GPACTE g ON s.StudentID = g.StudentID;
go
SELECT * FROM Academic.vw_PowerBI_Student_360;

--A9

-- Test üçün ödəniş məlumatları əlavə edirik
INSERT INTO Operations.Payments (StudentID, AmountPaid, DueDate, PaymentDate)
VALUES 
(1, 1500.00, '2026-02-01', '2026-01-25'),
(2, 2000.00, '2026-02-01', '2026-01-28'),
(3, 1800.00, '2026-03-01', '2026-02-15');
go
CREATE VIEW Operations.vw_PowerBI_Executive_KPIs AS
select
  (select count(*) from Academic.Students) as TotalStudents,
  (select count(*) from Academic.Teachers) as TotalTeachers,
  (select count(*) from Academic.Courses) as TotalCourses,
  (select round(avg(cast(Grade as float)),2) from Academic.Enrollments) as OverAllUniversityGPA,
  (select sum(AmountPaid) from Operations.Payments) AS TotalRevenue
  ;

  go
  SELECT * FROM Operations.vw_PowerBI_Executive_KPIs;