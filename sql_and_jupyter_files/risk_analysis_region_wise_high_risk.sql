-- -- active_inactive_table_risk_fewer_columns is the database created using sql query from a file sql_non_compliance_risk_and_score_full_database_creation. csv for this database is also saved

-- -- region wise high risk distribution
CREATE TABLE non_compliant_vehicles_high_risk_grouped_by_region AS
SELECT 
  region,
  COUNT(*) AS number,
  ROUND(
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), -- common practice to calculate percentage
    2
  ) AS percentage
FROM active_inactive_table_risk_fewer_columns
WHERE vehicle_status = 'INACTIVE' AND risk_category = 'high'
GROUP BY region
ORDER BY percentage DESC;