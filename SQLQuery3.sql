USE [EducationStruct_hw3];
GO




IF OBJECT_ID('GroupsLectures', 'U') IS NOT NULL
    DROP TABLE GroupsLectures;

IF OBJECT_ID('Lectures', 'U') IS NOT NULL
    DROP TABLE Lectures;

IF OBJECT_ID('GroupsCurators', 'U') IS NOT NULL
    DROP TABLE GroupsCurators;

IF OBJECT_ID('Teachers', 'U') IS NOT NULL
    DROP TABLE Teachers;

IF OBJECT_ID('Subjects', 'U') IS NOT NULL
    DROP TABLE Subjects;

IF OBJECT_ID('[Groups]', 'U') IS NOT NULL
    DROP TABLE [Groups];

IF OBJECT_ID('Departments', 'U') IS NOT NULL
    DROP TABLE Departments;
	 
IF OBJECT_ID('Faculties', 'U') IS NOT NULL
    DROP TABLE Faculties;

IF OBJECT_ID('Curators', 'U') IS NOT NULL
    DROP TABLE Curators;
------------------------------------------------------
CREATE TABLE Curators(
id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
[name] NVARCHAR(MAX) NOT NULL
	CONSTRAINT CK_Curators_name_notEmpty CHECK ([name]<>''),
surname NVARCHAR(MAX) NOT NULL
	CONSTRAINT CK_Curators_surname_notEmpty CHECK (surname<>'')
);

CREATE TABLE Faculties(
id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
financing MONEY NOT NULL
	CONSTRAINT DF_Faculties_financing_default DEFAULT (0)
	CONSTRAINT CK_Faculties_financing_nonNegative CHECK (financing >= 0),
[name] NVARCHAR(100) NOT NULL
	CONSTRAINT CK_Faculties_name_notEmpty CHECK ([name] <> '')
	CONSTRAINT UQ_name_unique UNIQUE
);

CREATE TABLE Departments(
id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
financing MONEY NOT NULL
	CONSTRAINT DF_financing_default DEFAULT (0)
	CONSTRAINT CK_financing_nonNegative CHECK (financing >= 0),
[name] NVARCHAR(100) NOT NULL
	CONSTRAINT CK_Departments_name_isNotEmpty CHECK ([name] <> ''),
facultyId INT NOT NULL,
	CONSTRAINT FK_Departments_facultyId FOREIGN KEY (facultyId) REFERENCES Faculties(id),
	CONSTRAINT UQ_Departments_name_unique UNIQUE([name])
);

CREATE TABLE [Groups](
id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
[name] NVARCHAR(10) NOT NULL
	CONSTRAINT CK_Groups_name_notEmpty CHECK ([name] <> ''),
[year] INT NOT NULL
	CONSTRAINT CK_Groups_year_range CHECK ([year] >= 1 and [year] <= 5),
departmentId INT NOT NULL,
	CONSTRAINT FK_Group_departmentId FOREIGN KEY (departmentId) REFERENCES Departments(id),
	CONSTRAINT UQ_Groups_name_unique UNIQUE([name])
);
--9
CREATE TABLE Teachers(
id	INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
[name]	NVARCHAR(MAX) NOT NULL
	CONSTRAINT CK_Teachers_name_notEmpty CHECK ([name]<>''),
salary MONEY NOT NULL
	CONSTRAINT CK_Teachers_salary_positive CHECK (salary > 0),
surname NVARCHAR(MAX) NOT NULL
	CONSTRAINT CK_Teachers_surname_notEmpty CHECK (surname<>'')
);
--5
CREATE TABLE GroupsCurators(
id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
curatorId INT NOT NULL,
	CONSTRAINT FK_GroupsCurators_curatorId FOREIGN KEY (curatorId) REFERENCES Curators(id),
groupId INT NOT NULL,
	CONSTRAINT FK_GroupsCurators_groupId FOREIGN KEY (groupId) REFERENCES Groups(id)
);
--8
CREATE TABLE Subjects(
id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
[name] NVARCHAR(100) NOT NULL
	CONSTRAINT CK_Subjects_name_notEmpty CHECK ([name]<>'')
	CONSTRAINT UQ_Subjects_name_unique UNIQUE ([name])
);
--7
CREATE TABLE Lectures(
id	INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
lectureRoom NVARCHAR(MAX) NOT NULL
	CONSTRAINT CK_Lectures_lectureRoom_notEmpty CHECK (lectureRoom<>''),
subjectId INT NOT NULL,
	CONSTRAINT FK_Lectures_subjectId FOREIGN KEY (subjectId) REFERENCES Subjects(id),
teacherId INT NOT NULL,
	CONSTRAINT FK_Lectures_teacherId FOREIGN KEY (teacherId) REFERENCES Teachers(id)
);
--6
CREATE TABLE GroupsLectures(
id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
groupId INT NOT NULL,
	CONSTRAINT FK_GroupsLectures_groupId FOREIGN KEY (groupId) REFERENCES Groups(id),
lectureId INT NOT NULL,
	CONSTRAINT FK_GroupsLectures_lectureId FOREIGN KEY (lectureId) REFERENCES Lectures(id)
);
-------------------------Запросы-----------------------------
--Вывести все возможные пары строк преподавателей и групп.
INSERT INTO Faculties ([name], financing) VALUES ('TestFaculty', 10000);
DECLARE @facultyId INT = SCOPE_IDENTITY();

INSERT INTO Departments ([name], financing, facultyId) VALUES ('TestDepartment', 5000, @facultyId);
DECLARE @departmentId INT = SCOPE_IDENTITY();

INSERT INTO [Groups] ([name], [year], departmentId) VALUES
('A1', 1, @departmentId),
('B2', 2, @departmentId),
('C3', 3, @departmentId);

INSERT INTO Teachers ([name], surname, salary) VALUES
('Mark', 'Manson', 999),
('Stiven', 'Kovi', 1350);

SELECT 
    T.surname + ' ' + T.[name] AS Teacher,
    G.[name] AS [Group]
FROM Teachers T
CROSS JOIN [Groups] G;

--Вывести названия факультетов, где фонд финансирования кафедр превышает фонд финансирования факультета.
SELECT
	F.[name] AS FacultyName
FROM Faculties F
JOIN Departments D ON D.facultyId = F.id
GROUP BY F.id, F.[name], F.financing
HAVING SUM(D.financing) > F.financing

--Вывести фамилии кураторов групп и названия курируемых групп.
SELECT
	C.surname AS CuratorSurname,
	G.[name] AS GroupName
FROM GroupsCurators GC
JOIN Curators C ON GC.curatorId=C.id
JOIN [Groups] G ON GC.groupId=G.id;


--Вывести фамилии преподавателей, читающих лекции в группе P107.
INSERT INTO Faculties ([name], financing)
VALUES ('Faculty of Human Sciences', 9999);
DECLARE @facultyId2 INT = SCOPE_IDENTITY();

INSERT INTO Departments ([name], financing, facultyId)
VALUES ('Department of Psychology and Education', 5000, @facultyId2);
DECLARE @departmentId2 INT = SCOPE_IDENTITY();

INSERT INTO [Groups] ([name], [year], departmentId)
VALUES ('P107', 1, @departmentId2);
DECLARE @groupId2 INT = SCOPE_IDENTITY();

INSERT INTO Teachers ([name], surname, salary) VALUES
('Devid', 'Allen', 900),
('Greg', 'Makkeon', 800);

INSERT INTO Subjects ([name])
VALUES ('Psychology & Personal Development'),
       ('Productivity & Essentialism');

INSERT INTO Lectures (lectureRoom, subjectId, teacherId) VALUES
('A101', 1, 1),
('B102', 2, 2);

INSERT INTO GroupsLectures (groupId, lectureId) VALUES
(@groupId2, 1),
(@groupId2, 2);

SELECT DISTINCT
    T.surname AS TeacherName
FROM Teachers AS T
JOIN Lectures L ON T.id = L.teacherId
JOIN GroupsLectures GL ON L.id = GL.lectureId
JOIN [Groups] G ON GL.groupId = G.id
WHERE G.[name] = 'P107';



--Вывести фамилии преподавателей и названия факультетов, где они читают лекции.
SELECT
	T.surname,
	F.[name]
FROM Teachers T
JOIN Lectures L ON T.id = L.teacherId
JOIN GroupsLectures GL ON L.id = GL.lectureId
JOIN Groups G ON GL.groupId = G.id
JOIN Departments D ON G.departmentId = D.id
JOIN Faculties F ON D.facultyId = F.id


--Выведите названия кафедр и группы, которые к ним относятся.
SELECT 
    D.[name] AS DepartmentName,
    G.[name] AS GroupName
FROM Departments D
JOIN [Groups] G ON G.departmentId = D.id;

--Выведите названия предметов, которые выкладывает преподаватель «Samantha Adams».
INSERT INTO Teachers ([name], surname, salary) VALUES
	('Samantha', 'Adams', 3210123);
DECLARE @samanthaId INT = SCOPE_IDENTITY();

INSERT INTO Teachers ([name], surname, salary) VALUES
	('Mark', 'Zuckerberg', 55000000);
DECLARE @markId INT = SCOPE_IDENTITY();


INSERT INTO Subjects ([name])
VALUES ('Advanced Algorithms');
DECLARE @subjectId INT = SCOPE_IDENTITY();

INSERT INTO Lectures (lectureRoom, subjectId, teacherId) VALUES
	('S_Room001', @subjectId, @samanthaId),
	('M_Room002', @subjectId, @markId);

SELECT
	T.[name] + ' ' + T.surname AS TeacherName,
	S.[name] AS SubjectName
FROM Teachers T
JOIN Lectures L ON T.id = L.teacherId
JOIN Subjects S ON L.subjectId = S.id
WHERE T.[name] = 'Samantha' AND T.surname = 'Adams';

--Выведите названия кафедр, на которых преподается предмет «Теория баз данных».
INSERT INTO Faculties ([name], financing)
VALUES ('Faculty of Computer Science', 10000);
DECLARE @facultyId3 INT = SCOPE_IDENTITY();

INSERT INTO Departments ([name], financing, facultyId)
VALUES ('Database Department', 5000, @facultyId3);
DECLARE @departmentId3 INT = SCOPE_IDENTITY();

INSERT INTO [Groups] ([name], [year], departmentId)
VALUES ('G1', 3, @departmentId3);
DECLARE @groupId3 INT = SCOPE_IDENTITY();

INSERT INTO Teachers ([name], surname, salary)
VALUES ('Mark', 'Zuckerberg', 55000000);
DECLARE @teacherId3 INT = SCOPE_IDENTITY();

INSERT INTO Subjects ([name])
VALUES ('Теория баз данных');
DECLARE @subjectId3 INT = SCOPE_IDENTITY();

INSERT INTO Lectures (lectureRoom, subjectId, teacherId)
VALUES ('M_Room002', @subjectId3, @teacherId3);
DECLARE @lectureId3 INT = SCOPE_IDENTITY();

INSERT INTO GroupsLectures (groupId, lectureId)
VALUES (@groupId3, @lectureId3);

SELECT DISTINCT
    D.[name] AS DepartmentName
FROM Subjects S
JOIN Lectures L ON S.id = L.subjectId
JOIN GroupsLectures GL ON L.id = GL.lectureId
JOIN [Groups] G ON GL.groupId = G.id
JOIN Departments D ON G.departmentId = D.id
WHERE S.[name] = 'Теория баз данных';


--Выведите названия групп, относящихся к факультету «Компьютерные науки».
SELECT
	G.[name] AS GroupName
FROM [Groups] G
JOIN Departments D ON G.departmentId = D.id
JOIN Faculties F ON D.facultyId = F.id
WHERE F.[name] = 'Компьютерные науки';


--Выведите названия групп 5 курса, а также названия факультетов, к которым они относятся.
SELECT
	G.[name] AS GroupName,
	F.[name] AS FacultyName
FROM [Groups] G
JOIN Departments D ON G.departmentId = D.id
JOIN Faculties F ON D.facultyId = F.id
WHERE G.[year] = 5;


--Вывести фамилии преподавателей и лекции, которые они читают (названия дисциплин и групп), причем только те лекции, которые читаются в аудитории «B103».
SELECT
	T.surname AS TeacherSurname,
    S.[name] AS SubjectName,
    G.[name] AS GroupName
FROM Teachers T
JOIN Lectures L ON T.id = L.teacherId
JOIN Subjects S ON L.subjectId = S.id
JOIN GroupsLectures GL ON L.id = GL.lectureId
JOIN [Groups] G ON GL.groupId = G.id
WHERE L.lectureRoom = 'B103';



