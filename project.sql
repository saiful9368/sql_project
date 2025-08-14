
CREATE DATABASE UniversityDB;
USE UniversityDB;

-- Create Departments table
CREATE TABLE Departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE Professors (
    professor_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);


CREATE TABLE Students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE,
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);


CREATE TABLE Courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100) NOT NULL,
    credits INT NOT NULL,
    department_id INT,
    professor_id INT,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id),
    FOREIGN KEY (professor_id) REFERENCES Professors(professor_id) ON DELETE CASCADE
);


CREATE TABLE Enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    enrollment_date DATE,
    grade VARCHAR(2), -- e.g., 'A', 'B+', 'F'
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

INSERT INTO Departments (department_name) VALUES
('Computer Science'),
('Mechanical Engineering'),
('Electronics and Communication');

INSERT INTO Professors (first_name, last_name, email, department_id) VALUES
('Dr. Alice', 'Smith', 'alice.s@university.edu', 1),
('Dr. Bob', 'Johnson', 'bob.j@university.edu', 1),
('Dr. Carol', 'Williams', 'carol.w@university.edu', 2);


INSERT INTO Students (first_name, last_name, date_of_birth, department_id) VALUES
('John', 'Doe', '2000-05-15', 1),
('Jane', 'Smith', '2001-08-20', 1),
('Peter', 'Jones', '2002-03-10', 2),
('Mary', 'Lee', '2001-11-25', 1);


INSERT INTO Courses (course_name, credits, department_id, professor_id) VALUES
('Database Systems', 4, 1, 1),
('Data Structures', 4, 1, 2),
('Thermodynamics', 3, 2, 3),
('Algorithms', 4, 1, 1);


INSERT INTO Enrollments (student_id, course_id, enrollment_date, grade) VALUES
(1, 1, '2024-01-20', 'A'),
(1, 2, '2024-01-20', 'B'),
(2, 1, '2024-01-22', 'A'),
(3, 3, '2024-01-25', 'C'),
(4, 1, '2024-01-25', 'B'),
(4, 2, '2024-01-25', 'A');


SELECT
    d.department_name,
    COUNT(s.student_id) AS number_of_students
FROM
    Departments d
LEFT JOIN
    Students s ON d.department_id = s.department_id
GROUP BY
    d.department_name;


SELECT
    p.first_name,
    p.last_name,
    COUNT(c.course_id) AS courses_taught
FROM
    Professors p
JOIN
    Courses c ON p.professor_id = c.professor_id
GROUP BY
    p.professor_id
HAVING
    COUNT(c.course_id) > 1;


SELECT
    s.first_name,
    s.last_name
FROM
    Students s
JOIN
    Enrollments e ON s.student_id = e.student_id
JOIN
    Courses c ON e.course_id = c.course_id
WHERE
    c.course_name IN ('Database Systems', 'Data Structures')
GROUP BY
    s.student_id
HAVING
    COUNT(DISTINCT c.course_id) = 2;


DELIMITER $$
CREATE PROCEDURE GetStudentCourses(
    IN student_id_param INT
)
BEGIN
    SELECT
        c.course_name,
        c.credits,
        e.enrollment_date,
        e.grade
    FROM
        Enrollments e
    JOIN
        Courses c ON e.course_id = c.course_id
    WHERE
        e.student_id = student_id_param;
END$$
DELIMITER ;


SELECT
    c.course_name,
    COUNT(e.student_id) AS enrollment_count
FROM
    Courses c
JOIN
    Enrollments e ON c.course_id = e.course_id
GROUP BY
    c.course_name
ORDER BY
    enrollment_count DESC
LIMIT 2;
