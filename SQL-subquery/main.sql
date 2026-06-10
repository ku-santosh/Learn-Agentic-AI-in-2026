CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    branch VARCHAR(30) NOT NULL
);

CREATE TABLE exam_scores (
    score_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL REFERENCES students(student_id),
    subject VARCHAR(30) NOT NULL,
    score INT NOT NULL CHECK (score BETWEEN 0 AND 100),
    exam_month VARCHAR(7) NOT NULL
);

CREATE TABLE projects (
    project_id SERIAL PRIMARY KEY,
    student_id INT NOT NULL REFERENCES students(student_id),
    title VARCHAR(80) NOT NULL,
    marks INT NOT NULL CHECK (marks BETWEEN 0 AND 100)
);

CREATE TABLE high_scorers_report (
    id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    student_name VARCHAR(50) NOT NULL,
    subject VARCHAR(30) NOT NULL,
    score INT NOT NULL,
    archived_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO students (name, branch) VALUES
('Rahul', 'CS'),
('Sneha', 'CS'),
('Amit', 'IT'),
('Priya', 'IT'),
('Rohan', 'CS'),
('Kavya', 'IT'),
('Arjun', 'CS'),
('Divya', 'IT');


INSERT INTO exam_scores (student_id, subject, score, exam_month) VALUES
(1, 'Math',    62, '2024-07'),
(1, 'SQL',     70, '2024-08'),
(1, 'Math',    72, '2024-09'),
(1, 'SQL',     88, '2024-09'),
(1, 'English', 65, '2024-10'),
(2, 'Math',    88, '2024-07'),
(2, 'SQL',     92, '2024-08'),
(2, 'Math',    91, '2024-09'),
(2, 'SQL',     95, '2024-09'),
(2, 'English', 78, '2024-10'),
(3, 'Math',    48, '2024-07'),
(3, 'SQL',     55, '2024-08'),
(3, 'Math',    55, '2024-09'),
(3, 'SQL',     60, '2024-09'),
(3, 'English', 70, '2024-10'),
(4, 'Math',    75, '2024-08'),
(4, 'SQL',     80, '2024-09'),
(4, 'SQL',     85, '2024-10'),
(4, 'English', 90, '2024-10'),
(6, 'Math',    70, '2024-09'),
(6, 'SQL',     78, '2024-10'),
(7, 'Math',    82, '2024-09'),
(7, 'SQL',     86, '2024-10'),
(8, 'Math',    68, '2024-09'),
(8, 'English', 72, '2024-10');


INSERT INTO projects (student_id, title, marks) VALUES
(1, 'Todo App in React', 78),
(2, 'E-commerce API', 96),
(3, 'Attendance Tracker', 72),
(4, 'Portfolio Website', 88),
(6, 'Blog CMS', 81),
(7, 'Chat App with WebSockets', 90);

SELECT AVG(score) AS class_average
FROM exam_scores;

SELECT
    s.name AS student_name,
    s.branch AS student_branch,
    e.score
FROM exam_scores AS e
INNER JOIN students AS s
    ON s.student_id = e.student_id
WHERE e.score > (
    SELECT AVG(score) AS class_average
    FROM exam_scores
);


SELECT
    s.name,
    s.branch,
    e.score
FROM exam_scores e
JOIN students s
    ON s.student_id = e.student_id
WHERE e.score > (
    SELECT AVG(score)
    FROM exam_scores
);


SELECT s.student_id,
       s.name,
       s.branch
FROM students s
WHERE EXISTS (
    SELECT 1
    FROM exam_scores e
    WHERE e.student_id = s.student_id
      AND e.score >= 90
)
AND EXISTS (
    SELECT 1
    FROM projects p
    WHERE p.student_id = s.student_id
      AND p.marks >= 85
);

SELECT
    s.student_id,
    s.name,
    s.branch
FROM students AS s
WHERE s.student_id IN (
    SELECT student_id
    FROM exam_scores
    WHERE score >= 90
)
AND s.student_id IN (
    SELECT student_id
    FROM projects
    WHERE marks >= 85
);

WITH cls_avg AS (
    SELECT AVG(score) AS class_average
    FROM exam_scores
)
SELECT
    s.name AS student_name,
    s.branch AS student_branch,
    e.score,
    ca.class_average
FROM exam_scores AS e
INNER JOIN students AS s
    ON s.student_id = e.student_id
CROSS JOIN cls_avg AS ca;


SELECT
    s.name,
    s.branch,
    e.score,
    (
        SELECT AVG(score)
        FROM exam_scores
    ) AS class_average
FROM exam_scores e
JOIN students s
    ON s.student_id = e.student_id;


WITH cls_avg AS (
    SELECT AVG(score) AS class_average
    FROM exam_scores
)
SELECT
    s.name,
    s.branch,
    e.subject,
    e.score
FROM exam_scores e
JOIN students s
    ON s.student_id = e.student_id
CROSS JOIN cls_avg ca
WHERE e.score > ca.class_average;   


SELECT
    s.name,
    s.branch,
    total_stats.total_score,
    total_stats.number_of_attempts
FROM (
    SELECT
        student_id,
        SUM(score) AS total_score,
        COUNT(*) AS number_of_attempts
    FROM exam_scores
    GROUP BY student_id
) AS total_stats
INNER JOIN students AS s
    ON s.student_id = total_stats.student_id;

SELECT
    student_id,
    SUM(score) AS total_score,
    COUNT(*) AS number_of_attempts
FROM exam_scores
GROUP BY student_id;  



WITH total_stats AS (
    SELECT
        student_id,
        SUM(score) AS total_score,
        COUNT(*) AS number_of_attempts
    FROM exam_scores
    GROUP BY student_id
)
SELECT
    s.name,
    s.branch,
    ts.total_score,
    ts.number_of_attempts
FROM total_stats ts
JOIN students s
    ON s.student_id = ts.student_id;


SELECT
    s.name,
    s.branch,
    total_stats.total_score,
    total_stats.number_of_attempts
FROM (
    SELECT
        student_id,
        SUM(score) AS total_score,
        COUNT(*) AS number_of_attempts
    FROM exam_scores
    GROUP BY student_id
) AS total_stats
INNER JOIN students AS s
    ON s.student_id = total_stats.student_id
ORDER BY total_stats.total_score DESC;  


WITH total_stats AS (
    SELECT
        student_id,
        SUM(score) AS total_score,
        COUNT(*) AS number_of_attempts
    FROM exam_scores
    GROUP BY student_id
)
SELECT
    RANK() OVER (ORDER BY ts.total_score DESC) AS rank,
    s.name,
    s.branch,
    ts.total_score,
    ts.number_of_attempts
FROM total_stats ts
JOIN students s
    ON s.student_id = ts.student_id
ORDER BY ts.total_score DESC;


SELECT
    s.name,
    s.branch,
    SUM(e.score) AS total_score,
    COUNT(*) AS number_of_attempts,
    ROUND(AVG(e.score), 2) AS average_score
FROM students s
JOIN exam_scores e
    ON s.student_id = e.student_id
GROUP BY s.student_id, s.name, s.branch
ORDER BY total_score DESC;


SELECT
    s.name,
    s.branch,
    p.title AS project_name,
    p.marks AS project_marks,
    avg_scores.avg_exam_score
FROM projects p
INNER JOIN students s
    ON s.student_id = p.student_id
INNER JOIN (
    SELECT
        student_id,
        ROUND(AVG(score), 2) AS avg_exam_score
    FROM exam_scores
    GROUP BY student_id
) avg_scores
    ON avg_scores.student_id = p.student_id;


SELECT
    s.name,
    s.branch,
    p.title,
    p.marks,
    (
        SELECT ROUND(AVG(e.score), 2)
        FROM exam_scores e
        WHERE e.student_id = p.student_id
    ) AS avg_exam_score
FROM projects p
INNER JOIN students s
    ON s.student_id = p.student_id;

SELECT
    s.name,
    s.branch,
    p.title,
    p.marks,
    exam_avg.avg_score
FROM projects AS p
INNER JOIN students AS s
    ON s.student_id = p.student_id
INNER JOIN (
    SELECT
        student_id,
        AVG(score) AS avg_score
    FROM exam_scores
    GROUP BY student_id
) AS exam_avg
    ON exam_avg.student_id = p.student_id;  

WITH exam_avg AS (
    SELECT
        student_id,
        AVG(score) AS avg_score
    FROM exam_scores
    GROUP BY student_id
)
SELECT
    s.name,
    s.branch,
    p.title,
    p.marks,
    exam_avg.avg_score
FROM projects p
JOIN students s
    ON s.student_id = p.student_id
JOIN exam_avg
    ON exam_avg.student_id = p.student_id;   



-- Solution Using a Derived Table
SELECT
    s.name,
    e.subject,
    e.score,
    avg_tbl.class_avg
FROM exam_scores e
JOIN students s
    ON s.student_id = e.student_id
CROSS JOIN (
    SELECT AVG(score) AS class_avg
    FROM exam_scores
) avg_tbl
WHERE e.score > avg_tbl.class_avg;

-- Solution Using a CTE

WITH class_avg AS (
    SELECT AVG(score) AS avg_score
    FROM exam_scores
)
SELECT
    s.name,
    e.subject,
    e.score,
    ca.avg_score
FROM exam_scores e
JOIN students s
    ON s.student_id = e.student_id
CROSS JOIN class_avg ca
WHERE e.score > ca.avg_score;


INSERT INTO high_scorers_report (
    student_id,
    student_name,
    subject,
    score
)
SELECT
    s.student_id,
    s.name,
    e.subject,
    e.score
FROM exam_scores AS e
INNER JOIN students AS s
    ON s.student_id = e.student_id
WHERE e.score > (
    SELECT AVG(score)
    FROM exam_scores
);

SELECT *
FROM high_scorers_report;