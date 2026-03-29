-- -- active_inactive_table_risk_fewer_columns is the database created using sql query from a file sql_non_compliance_risk_and_score_full_database_creation. csv for this database is also saved

-- -- region wise weighted average risk scores (0 is safest, 1 is riskiest)
CREATE TABLE average_risk_score_region_wise AS
SELECT 
  region,
  ROUND(AVG(risk_score), 2) AS avg_risk_score
FROM active_inactive_table_risk_fewer_columns
GROUP BY region
ORDER BY avg_risk_score DESC;