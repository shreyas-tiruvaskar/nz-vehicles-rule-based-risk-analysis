-- -- (csv for active_inactive_table downloaded from NZTA open vehicle data Dashboard for Oct-2022)
-- -- following block modifies active_inactive_table

-- -- to create the table which has inactive or non-compliance percentage
-- CREATE TABLE active_inactive_count_table_oct_2022 AS
-- SELECT
--     region,
--     inactive,
--     active,
--     ROUND(inactive*1.0 / (inactive + active) * 100, 4) AS inactive_percentage
--     FROM(
--         SELECT
--             region,
--             SUM(CASE WHEN vehicle_status = 'INACTIVE' THEN registration_counts_selected_months ELSE 0 END) AS inactive,
--             SUM(CASE WHEN vehicle_status = 'ACTIVE' THEN registration_counts_selected_months ELSE 0 END) AS active
--             FROM active_inactive_table
--             WHERE year_nz_1st_reg > 2000 AND registration_mmm_yyyy = 'Oct 2022'
--             GROUP BY region
--      )
-- ORDER BY active DESC;
-- SELECT * FROM active_inactive_count_table_oct_2022;

-- -- (csv for tms_daily_traffic_counts is the bronze layer counts table from ETL pipeline project (stored on Azure))
-- SELECT * FROM tms_daily_traffic_counts LIMIT 3;

-- following is to add yyyy_mm column so that I can select 2022-oct
-- ALTER TABLE tms_daily_traffic_counts ADD COLUMN yyyy_mm STRING;
-- UPDATE tms_daily_traffic_counts
-- SET yyyy_mm = SUBSTR(startDate, 7, 4) || '-' || SUBSTR(startDate, 4, 2);

-- -- creating a table with counts grouped by region
-- CREATE TABLE counts_grouped_by_region_oct22 AS
-- SELECT
--     regionName,
--     SUM(trafficCount) total_counts
--     FROM tms_daily_traffic_counts
--     WHERE yyyy_mm = '2022-10'
--     GROUP BY regionName
--     SORT BY total_counts DESC;

-- -- changing entries in regionName to have just names of the regions and not the numbers in front
-- UPDATE counts_grouped_by_region_oct22 SET regionName = SUBSTR(regionName, 6);

-- -- splitting Nelson-Marlborough into separate entries
-- INSERT INTO counts_grouped_by_region_oct22 (regionName, total_counts)
-- WITH counts AS (
--     SELECT
--         SUM(CASE 
--             WHEN regionName = 'Nelson/Marlborough' 
--             THEN total_counts ELSE 0 
--         END) AS nelson_marlb_counts
--     FROM counts_grouped_by_region_oct22
-- )
-- SELECT 'Nelson', nelson_marlb_counts / 2 FROM counts
-- UNION ALL -- to insert two lines together. if simply joined by commas, then give error.
-- SELECT 'Marlborough', nelson_marlb_counts / 2 FROM counts;

-- -- deleting the combined entry
-- DELETE FROM counts_grouped_by_region_oct22 WHERE regionName = 'Nelson/Marlborough';

-- -- changing two names from active inactive table to match the names in counts_grouped_by_region_oct22
-- UPDATE active_inactive_count_table_oct_2022 SET region = REPLACE(region, "MANAWATU-WHANGANUI REGION", "MANAWATU-WANGANUI REGION");
-- UPDATE active_inactive_count_table_oct_2022 SET region = REPLACE(region, "HAWKE'S BAY REGION", "HAWKES BAY REGION");

-- -- joining the two tables by name
-- CREATE TABLE counts_with_non_compliance_grouped_by_region_oct22 AS
-- SELECT 
--     c.regionName regionName,
--     a.active active,
--     a.inactive inactive,
--     a.inactive_percentage non_compliance_percentage,
--     CAST(c.total_counts AS int) traffic_count,
--     CAST(c.total_counts * a.inactive_percentage /100 AS int) number_without_rego
-- FROM counts_grouped_by_region_oct22 c
-- LEFT JOIN active_inactive_count_table_oct_2022 a
--     ON LOWER(SUBSTR(a.region, 1, LENGTH(a.region) - 6))
--     LIKE '%' || LOWER(c.regionName) || '%'
-- ORDER BY number_without_rego DESC
-- ;

SELECT * FROM counts_with_non_compliance_grouped_by_region_oct22;
-- saved this table as a csv file 