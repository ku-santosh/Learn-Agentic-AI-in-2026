-- Placement Eligibility
SELECT s.student_id,s.name,s.branch
FROM students s
WHERE EXISTS (
 SELECT 1 FROM exam_scores e
 WHERE e.student_id=s.student_id
 AND e.score>=90
)
AND EXISTS (
 SELECT 1 FROM projects p
 WHERE p.student_id=s.student_id
 AND p.marks>=85
);
