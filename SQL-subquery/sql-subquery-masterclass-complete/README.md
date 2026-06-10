# SQL Subquery Master Class (PostgreSQL)

## Contents
- Environment Setup
- Data Model
- Schema
- Sample Data
- Scalar Subqueries
- IN / EXISTS / NOT EXISTS
- Correlated Subqueries
- Derived Tables
- CTEs
- ANY / ALL
- LATERAL JOIN
- Reporting Tables
- EXPLAIN ANALYZE
- Index Tuning
- Interview Questions
- Practice Exercises

## Core Schema

```sql
CREATE TABLE students (...);
CREATE TABLE exam_scores (...);
CREATE TABLE projects (...);

CREATE TABLE high_scorers_report (
    id SERIAL PRIMARY KEY,
    student_id INT NOT NULL,
    student_name VARCHAR(50) NOT NULL,
    subject VARCHAR(30) NOT NULL,
    score INT NOT NULL,
    archived_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```
