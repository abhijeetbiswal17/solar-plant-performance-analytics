
/*
========================================================
PROJECT: SOLAR POWER PLANT PERFORMANCE ANALYTICS
========================================================

FILE NAME:
01_solar_database_setup.sql

DATABASE:
solar_analytics

TABLE:
solar_generation

PROJECT DETAILS:
Location       : Bhubaneswar, Odisha, India
Plant Capacity : 100 kWp
Plant Type     : On-Grid Solar PV
Data Source    : PVGIS (Modeled Solar Generation)
Data Year      : 2023
Total Records  : 8,760 hourly observations

OBJECTIVE:
1. Verify PostgreSQL database connection.
2. Create the solar generation table.
3. Prepare the table for CSV data import.
4. Verify imported records.
5. Inspect timestamps and solar generation values.
6. Perform initial data validation.

TOOLS:
Excel Power Query, PostgreSQL, pgAdmin 4,
Python, Power BI and GitHub

========================================================
*/


/*
--------------------------------------------------------
QUERY 1: VERIFY DATABASE CONNECTION
--------------------------------------------------------

PURPOSE:
Confirm that pgAdmin Query Tool is connected
to the correct PostgreSQL database.

EXPECTED RESULT:
solar_analytics
*/

SELECT
    current_database() AS database_name;


/*
--------------------------------------------------------
QUERY 2: CREATE SOLAR GENERATION TABLE
--------------------------------------------------------

PURPOSE:
Create a structured SQL table to store the cleaned
hourly solar PV generation and weather dataset.

DATA TYPES:
VARCHAR   - Text or original timestamp
TIMESTAMP - Date and time
DATE      - Calendar date
NUMERIC   - Decimal measurements
INTEGER   - Whole-number indicators

NOTE:
IF NOT EXISTS prevents an error when the table
already exists. It does not change an existing
table or check whether its columns match.
*/

CREATE TABLE IF NOT EXISTS solar_generation (

    -- Original PVGIS timestamp stored as text
    time_raw VARCHAR(20),

    -- Converted date and time from PVGIS
    timestamp_pvgis TIMESTAMP,

    -- Date extracted from the timestamp
    date_pvgis DATE,

    -- Modeled hourly solar energy in kWh
    energy_kwh NUMERIC(12,3),

    -- Modeled solar PV output power in watts
    power_w NUMERIC(12,2),

    -- Direct solar irradiance on the tilted plane
    direct_irradiance_wm2 NUMERIC(12,3),

    -- Diffuse solar irradiance on the tilted plane
    diffuse_irradiance_wm2 NUMERIC(12,3),

    -- Ground-reflected solar irradiance
    reflected_irradiance_wm2 NUMERIC(12,3),

    -- Sun elevation angle in degrees
    solar_elevation_deg NUMERIC(8,3),

    -- Ambient air temperature in degrees Celsius
    ambient_temperature_c NUMERIC(8,3),

    -- Wind speed measured at 10 m, in m/s
    wind_speed_ms NUMERIC(8,3),

    -- PVGIS interpolation/reconstruction indicator
    interpolation_flag INTEGER

);


/*
--------------------------------------------------------
QUERY 3: VERIFY TABLE CREATION
--------------------------------------------------------

PURPOSE:
Confirm that the solar_generation table exists
inside the public schema.

EXPECTED RESULT:
solar_generation
*/

SELECT
    table_schema,
    table_name

FROM information_schema.tables

WHERE table_schema = 'public'
  AND table_name = 'solar_generation';


/*
--------------------------------------------------------
QUERY 4: VERIFY TABLE COLUMN STRUCTURE
--------------------------------------------------------

PURPOSE:
Display column names, data types and their order.

USE:
Check whether the SQL table matches the cleaned
CSV file before importing the records.

EXPECTED:
12 columns
*/

SELECT
    ordinal_position AS column_number,

    column_name,

    data_type

FROM information_schema.columns

WHERE table_schema = 'public'
  AND table_name = 'solar_generation'

ORDER BY ordinal_position;


/*
--------------------------------------------------------
CSV IMPORT - PERFORMED USING pgAdmin 4
--------------------------------------------------------

IMPORT FILE:
solar_generation_cleaned_2023_sql.csv

IMPORT STEPS:
1. Right-click public.solar_generation.
2. Select Import/Export Data.
3. Choose Import.
4. Select the cleaned CSV file.
5. Set Format = CSV.
6. Set Header = Yes.
7. Set Delimiter = comma.
8. Set Encoding = UTF8.
9. Select all 12 columns in their original order.
10. Click OK to import the data.

NOTE:
The CSV import is performed through pgAdmin's
Import/Export Data interface.

Do not import the same file again without checking
the table because this could duplicate the records.

--------------------------------------------------------
*/


/*
--------------------------------------------------------
QUERY 5: COUNT IMPORTED RECORDS
--------------------------------------------------------

PURPOSE:
Verify that all hourly solar generation observations
were successfully imported from the CSV file.

EXPECTED RESULT:
8760 records

A complete non-leap year contains:
365 days x 24 hours = 8760 hourly observations.
*/

SELECT
    COUNT(*) AS total_records

FROM solar_generation;


/*
--------------------------------------------------------
QUERY 6: DISPLAY FIRST 10 SOLAR RECORDS
--------------------------------------------------------

PURPOSE:
Inspect imported solar generation measurements.

USE:
Verify timestamps, PV power, energy, irradiance
and weather values.

ORDER BY:
Display observations in chronological order.
*/

SELECT
    *

FROM solar_generation

ORDER BY timestamp_pvgis ASC

LIMIT 10;


/*
--------------------------------------------------------
QUERY 7: CHECK DATA DATE RANGE
--------------------------------------------------------

PURPOSE:
Identify the first and last timestamps imported
into the SQL table.

EXPECTED YEAR:
2023

USE:
Verify that the dataset covers the intended period.
*/

SELECT

    -- Earliest timestamp in the dataset
    MIN(timestamp_pvgis) AS first_timestamp,

    -- Latest timestamp in the dataset
    MAX(timestamp_pvgis) AS last_timestamp,

    -- Number of distinct calendar dates
    COUNT(DISTINCT date_pvgis) AS total_days

FROM solar_generation;


/*
--------------------------------------------------------
QUERY 8: CHECK MISSING VALUES
--------------------------------------------------------

PURPOSE:
Identify missing timestamps, generation values
and weather measurements.

EXPECTED RESULT:
Zero missing values for the cleaned dataset.
*/

SELECT

    -- Missing timestamp observations
    COUNT(*) FILTER (
        WHERE timestamp_pvgis IS NULL
    ) AS missing_timestamps,

    -- Missing solar energy observations
    COUNT(*) FILTER (
        WHERE energy_kwh IS NULL
    ) AS missing_energy,

    -- Missing PV power observations
    COUNT(*) FILTER (
        WHERE power_w IS NULL
    ) AS missing_power,

    -- Missing temperature observations
    COUNT(*) FILTER (
        WHERE ambient_temperature_c IS NULL
    ) AS missing_temperature,

    -- Missing direct irradiance observations
    COUNT(*) FILTER (
        WHERE direct_irradiance_wm2 IS NULL
    ) AS missing_direct_irradiance

FROM solar_generation;


/*
--------------------------------------------------------
QUERY 9: CHECK DUPLICATE TIMESTAMPS
--------------------------------------------------------

PURPOSE:
Detect repeated hourly timestamps in the imported
dataset.

FORMULA:
Total records - distinct timestamps

EXPECTED RESULT:
0 duplicate timestamps
*/

SELECT

    COUNT(*) AS total_records,

    COUNT(DISTINCT timestamp_pvgis)
        AS unique_timestamps,

    COUNT(*) - COUNT(DISTINCT timestamp_pvgis)
        AS duplicate_timestamps

FROM solar_generation;


/*
--------------------------------------------------------
QUERY 10: CHECK INVALID POWER AND ENERGY VALUES
--------------------------------------------------------

PURPOSE:
Identify negative PV generation measurements.

NOTE:
Zero PV power during nighttime is valid
and must not be considered an error.

EXPECTED RESULT:
0 negative power records
0 negative energy records
*/

SELECT

    -- Count negative PV power observations
    COUNT(*) FILTER (
        WHERE power_w < 0
    ) AS negative_power_records,

    -- Count negative hourly energy observations
    COUNT(*) FILTER (
        WHERE energy_kwh < 0
    ) AS negative_energy_records,

    -- Lowest modeled power
    MIN(power_w) AS minimum_power_w,

    -- Highest modeled power
    MAX(power_w) AS maximum_power_w

FROM solar_generation;


/*
--------------------------------------------------------
QUERY 11: VERIFY ANNUAL GENERATION
--------------------------------------------------------

PURPOSE:
Calculate the total modeled solar energy generated
during 2023.

FORMULA:
Annual Energy = SUM(Hourly Energy)

UNIT:
kWh

EXPECTED APPROXIMATE RESULT:
142685.55 kWh
*/

SELECT

    ROUND(
        SUM(energy_kwh),
        2
    ) AS annual_generation_kwh

FROM solar_generation;


/*
--------------------------------------------------------
QUERY 12: INITIAL ANNUAL PERFORMANCE SUMMARY
--------------------------------------------------------

PURPOSE:
Calculate annual generation, specific yield and
capacity utilization factor (CUF).

PLANT CAPACITY:
100 kWp (assumed 100 kW nominal capacity)

FORMULAS:

Specific Yield (kWh/kWp) =
    Annual Energy (kWh) / 100

CUF (%) =
    Annual Energy (kWh)
    / (100 kW * 8760 hours) * 100

EXPECTED APPROXIMATE RESULTS:
Annual Energy  : 142685.55 kWh
Specific Yield : 1426.86 kWh/kWp
Annual CUF     : 16.29%

NOTE:
These are modeled PVGIS results, not measured
operational performance from a real plant.
*/

SELECT

    -- Total imported hourly records
    COUNT(*) AS total_hours,

    -- Annual modeled solar generation in kWh
    ROUND(
        SUM(energy_kwh),
        2
    ) AS annual_generation_kwh,

    -- Specific yield in kWh/kWp
    ROUND(
        SUM(energy_kwh) / 100,
        2
    ) AS specific_yield_kwh_kwp,

    -- CUF as a percentage
    ROUND(
        SUM(energy_kwh) * 100.0
        / (100 * 8760),
        2
    ) AS annual_cuf_percent

FROM solar_generation;


/*
========================================================
END OF FILE: 01_solar_database_setup.sql

NEXT FILE:
02_solar_generation_analysis.sql

NEXT ANALYSIS:
1. Monthly solar generation
2. Monthly CUF
3. Highest-generation days
4. Lowest-generation days
5. Solar performance trends
6. SQL views for Power BI

========================================================
*/



