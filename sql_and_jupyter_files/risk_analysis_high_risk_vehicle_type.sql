-- -- active_inactive_table_risk_fewer_columns is the database created using sql query from a file sql_non_compliance_risk_and_score_full_database_creation. csv for this database is also saved

-- -- for non-compliant vehicles breakdown of the high risk category according to vehicle type
CREATE TABLE non_compliant_vehicles_high_risk_category_grouped_by_vehicle_type AS
SELECT 
  vehicle_type, 
  COUNT(*) AS number,
  ROUND(
    COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), -- common practice to calculate percentage
    2
  ) AS percentage
FROM active_inactive_table_risk_fewer_columns
WHERE vehicle_status = 'INACTIVE' AND risk_category = 'high'
GROUP BY vehicle_type
ORDER BY percentage DESC;