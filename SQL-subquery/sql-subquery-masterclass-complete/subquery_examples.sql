-- Scalar Subquery
SELECT s.name,e.score
FROM exam_scores e
JOIN students s ON s.student_id=e.student_id
WHERE e.score > (SELECT AVG(score) FROM exam_scores);

-- IN
SELECT *
FROM students
WHERE student_id IN (
 SELECT student_id FROM exam_scores WHERE score>=90
);

-- EXISTS
SELECT *
FROM students s
WHERE EXISTS (
 SELECT 1 FROM exam_scores e
 WHERE e.student_id=s.student_id
);

-- Correlated Subquery
SELECT p.title,
(
 SELECT AVG(score)
 FROM exam_scores e
 WHERE e.student_id=p.student_id
) avg_score
FROM projects p;
