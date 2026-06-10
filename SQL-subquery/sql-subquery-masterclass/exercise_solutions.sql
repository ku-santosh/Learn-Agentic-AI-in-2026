-- Students with exams
SELECT *
FROM students s
WHERE EXISTS (
 SELECT 1
 FROM exam_scores e
 WHERE e.student_id=s.student_id
);
