-- Scalar Subquery
SELECT s.name,e.score
FROM exam_scores e
JOIN students s ON s.student_id=e.student_id
WHERE e.score > (SELECT AVG(score) FROM exam_scores);

-- EXISTS
SELECT *
FROM students s
WHERE EXISTS (
  SELECT 1 FROM exam_scores e
  WHERE e.student_id=s.student_id
);
