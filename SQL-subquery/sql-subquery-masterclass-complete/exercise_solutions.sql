Q1 Students with exams
Q2 Students without exams
Q3 Students with projects
Q4 Students without projects
Q5 Scores above average

-- Sample Solution
SELECT *
FROM students s
WHERE EXISTS (
 SELECT 1 FROM exam_scores e
 WHERE e.student_id=s.student_id
);
