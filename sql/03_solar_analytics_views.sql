
/*
=====================================================
PROJECT: SOLAR POWER PLANT PERFORMANCE ANALYTICS
FILE: 03_solar_analytics_views.sql

QUERY 1: CREATE DAILY SOLAR PERFORMANCE VIEW

OBJECTIVE:
Create a reusable view to analyze daily generation,
specific yield, CUF, irradiance, and weather.

PLANT CAPACITY: 100 kWp
DATA SOURCE: PVGIS 2023 (Modeled Data)
=====================================================
*/

CREATE OR REPLACE VIEW vw_solar_daily_performance AS

SELECT
    -- Calendar date of solar generation
    date_pvgis AS generation_date,

    -- Count hourly observations for each day
    COUNT(*) AS hours_recorded,

    -- Total daily solar energy generation in kWh
    ROUND(
        SUM(energy_kwh),
        2
    ) AS daily_generation_kwh,

    -- Daily specific yield in kWh/kWp
    -- Formula: Daily Energy / 100 kWp
    ROUND(
        SUM(energy_kwh) / 100,
        2
    ) AS specific_yield_kwh_kwp,

    -- Daily Capacity Utilization Factor (%)
    -- Formula: Energy / (100 kW * 24 hours) * 100
    ROUND(
        SUM(energy_kwh) * 100.0 / (100 * 24),
        2
    ) AS daily_cuf_percent,

    -- Highest modeled PV power during the day
    ROUND(
        MAX(power_w),
        2
    ) AS peak_power_w,

    -- Average total plane-of-array irradiance (W/m2)
    -- Direct + Diffuse + Reflected components
    ROUND(
        AVG(
            direct_irradiance_wm2
            + diffuse_irradiance_wm2
            + reflected_irradiance_wm2
        ),
        2
    ) AS avg_irradiance_wm2,

    -- Average daily ambient temperature in Celsius
    ROUND(
        AVG(ambient_temperature_c),
        2
    ) AS avg_temperature_c,

    -- Average wind speed in metres per second
    ROUND(
        AVG(wind_speed_ms),
        2
    ) AS avg_wind_speed_ms

FROM solar_generation

-- Combine hourly records by calendar date
GROUP BY date_pvgis;


/*
QUERY 2: VERIFY DAILY PERFORMANCE VIEW

OBJECTIVE:
Confirm that the daily view contains
365 records for the year 2023.
*/

SELECT
    COUNT(*) AS total_days
FROM vw_solar_daily_performance;


/*
QUERY 3: INSPECT DAILY SOLAR PERFORMANCE

OBJECTIVE:
Display the first 10 daily records
and verify that the view returns
generation and performance metrics.
*/

SELECT *
FROM vw_solar_daily_performance
ORDER BY generation_date
LIMIT 10;


/*
=====================================================
PROJECT: SOLAR POWER PLANT PERFORMANCE ANALYTICS
FILE: 03_solar_analytics_views.sql

QUERY 4: CREATE MONTHLY SOLAR PERFORMANCE VIEW

OBJECTIVE:
Create a reusable SQL view to calculate monthly
solar generation, specific yield, CUF, and
weather-related performance indicators.

DATABASE: solar_analytics
SOURCE VIEW: vw_solar_daily_performance
PLANT CAPACITY: 100 kWp
DATA YEAR: 2023

EXPECTED OUTPUT:
12 rows - January to December 2023
=====================================================
*/

CREATE OR REPLACE VIEW vw_solar_monthly_performance AS

SELECT

    -- First day of the month, stored as a DATE
    DATE_TRUNC('month', generation_date)::DATE
        AS generation_month,

    -- Count the number of days recorded in each month
    COUNT(*) AS days_recorded,

    -- Sum hourly observation counts across the month
    SUM(hours_recorded) AS hours_recorded,

    -- Calculate total monthly solar generation (kWh)
    ROUND(
        SUM(daily_generation_kwh),
        2
    ) AS monthly_generation_kwh,

    -- Calculate monthly specific yield (kWh/kWp)
    -- Formula: Monthly Generation / 100 kWp
    ROUND(
        SUM(daily_generation_kwh) / 100,
        2
    ) AS specific_yield_kwh_kwp,

    -- Calculate monthly CUF (%)
    -- Formula:
    -- Monthly Energy / (100 kW * Calendar Hours) * 100
    ROUND(
        SUM(daily_generation_kwh) * 100.0
        / (100 * (COUNT(*) * 24)),
        2
    ) AS monthly_cuf_percent,

    -- Calculate average daily generation (kWh/day)
    ROUND(
        AVG(daily_generation_kwh),
        2
    ) AS avg_daily_generation_kwh,

    -- Find the highest daily peak power in the month
    ROUND(
        MAX(peak_power_w),
        2
    ) AS monthly_peak_power_w,

    -- Calculate average irradiance
    -- Based on daily mean irradiance measurements
    ROUND(
        AVG(avg_irradiance_wm2),
        2
    ) AS avg_irradiance_wm2,

    -- Calculate monthly average ambient temperature
    ROUND(
        AVG(avg_temperature_c),
        2
    ) AS avg_temperature_c,

    -- Calculate monthly average wind speed
    ROUND(
        AVG(avg_wind_speed_ms),
        2
    ) AS avg_wind_speed_ms

FROM vw_solar_daily_performance

-- Group daily records into calendar months
GROUP BY
    DATE_TRUNC('month', generation_date)

-- ORDER BY is applied when selecting from the view
;


/*
QUERY 5: VERIFY MONTHLY VIEW RECORD COUNT

OBJECTIVE:
Check that the monthly view contains exactly
12 records, representing January to December 2023.
*/

SELECT
    -- Count the number of monthly records
    COUNT(*) AS total_months

FROM vw_solar_monthly_performance;


/*
QUERY 6: DISPLAY MONTHLY SOLAR PERFORMANCE

OBJECTIVE:
Examine monthly generation, CUF, specific yield,
peak power and weather data for the 100 kWp plant.

SOURCE:
vw_solar_monthly_performance
*/

SELECT
    -- First calendar date of each month
    generation_month,

    -- Number of days and hourly records in the month
    days_recorded,
    hours_recorded,

    -- Total modeled electricity production (kWh)
    monthly_generation_kwh,

    -- Monthly generation per installed kWp
    specific_yield_kwh_kwp,

    -- Monthly capacity utilization factor (%)
    monthly_cuf_percent,

    -- Average electricity generated per day
    avg_daily_generation_kwh,

    -- Highest modeled PV power during the month
    monthly_peak_power_w,

    -- Average plane-of-array irradiance (W/m²)
    avg_irradiance_wm2,

    -- Average ambient temperature (°C)
    avg_temperature_c,

    -- Average wind speed (m/s)
    avg_wind_speed_ms

FROM vw_solar_monthly_performance

-- Arrange results January through December
ORDER BY generation_month;



/*
QUERY 7: VALIDATE MONTHLY GENERATION

OBJECTIVE:
Compare annual energy calculated from:
1. Original hourly solar_generation table.
2. Monthly performance reporting view.

EXPECTED RESULT:
Approximately 142,685.55 kWh.

A small difference can result from rounding
daily generation before monthly aggregation.
*/

SELECT
    -- Total annual generation from hourly records
    (
        SELECT ROUND(SUM(energy_kwh), 2)
        FROM solar_generation
    ) AS annual_energy_hourly_kwh,

    -- Annual generation from the 12 monthly records
    (
        SELECT ROUND(SUM(monthly_generation_kwh), 2)
        FROM vw_solar_monthly_performance
    ) AS annual_energy_monthly_kwh,

    -- Difference between source and reporting view
    (
        SELECT ROUND(SUM(energy_kwh), 2)
        FROM solar_generation
    )
    -
    (
        SELECT ROUND(SUM(monthly_generation_kwh), 2)
        FROM vw_solar_monthly_performance
    ) AS difference_kwh;


	
