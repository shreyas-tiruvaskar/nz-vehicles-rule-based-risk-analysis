-- -- (csv for active_inactive_table downloaded from NZTA open vehicle data Dashboard for Oct-2022)
-- -- following block modifies active_inactive_table

SELECT * FROM active_inactive_table LIMIT 5;
SELECT DISTINCT vehicle_type FROM active_inactive_table;

-- creating a copy of the table where I'll add risk and risk score column which follows the rules I set
CREATE TABLE active_inactive_table_risk AS
SELECT * FROM active_inactive_table
WHERE year_nz_1st_reg > 2000
;
-- adding risk column
ALTER TABLE active_inactive_table_risk ADD COLUMN risk_category STRING;
UPDATE active_inactive_table_risk
SET risk_category = CASE
    WHEN vehicle_type IN (
        'BUS',
        'GOODS VAN/TRUCK/UTILITY',
        'PASSENGER CAR/VAN',
        'MOTORCYCLE',
        'HIGH SPEED AGRICULTURAL VEHICLE'
    ) THEN 'high'

    WHEN vehicle_type IN (
        'MOTOR CARAVAN',
        'MOPED',
        'SPECIAL PURPOSE VEHICLE'
    ) THEN 'med'

    WHEN vehicle_type IN (
        'TRAILER/CARAVAN',
        'TRAILER NOT DESIGNED FOR H/WAY USE',
        'ATV',
        'MOBILE MACHINE',
        'TRACTOR',
        'AGRICULTURAL MACHINE'
    ) THEN 'low'

    ELSE 'low'
END;

-- adding risk_score column
ALTER TABLE active_inactive_table_risk ADD COLUMN risk_score FLOAT;
UPDATE active_inactive_table_risk
SET risk_score = CASE
    WHEN vehicle_status = 'INACTIVE' AND risk_category = 'high' THEN 1.0

    WHEN vehicle_status = 'INACTIVE' AND risk_category = 'med' THEN 0.8

    WHEN vehicle_status = 'INACTIVE' AND risk_category = 'low' THEN 0.5

    WHEN vehicle_status = 'ACTIVE' THEN 0.0

    ELSE 0.0
END;

-- creating a table with only the columns I want to use for the analysis 
-- (not deleting columns as it's not supported, better way of creating a new table and dropping the older one if needed)
CREATE TABLE active_inactive_table_risk_fewer_columns AS
SELECT
  vehicle_status,
  registration_counts_selected_months,
  risk_category,
  risk_score,
  region,
  vehicle_type,
  registration_mmm_yyyy
FROM active_inactive_table_risk;


SELECT COUNT(*) FROM active_inactive_table_risk_fewer_columns;
-- 261991 rows

SELECT * FROM active_inactive_table_risk_fewer_columns;
-- saving this csv