CREATE INDEX idx_exam_student ON exam_scores(student_id);
CREATE INDEX idx_exam_score ON exam_scores(score);
CREATE INDEX idx_project_student ON projects(student_id);

EXPLAIN ANALYZE
SELECT *
FROM exam_scores
WHERE score > (
  SELECT AVG(score) FROM exam_scores
);
