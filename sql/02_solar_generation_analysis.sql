

/*
PROJECT: Solar Power Plant Performance Analytics
QUERY 1: Monthly Solar Generation Analysis

OBJECTIVE:
Calculate total monthly solar energy generation
in kWh and MWh for the year 2023.

PLANT CAPACITY: 100 kWp
DATABASE: solar_analytics
TABLE: solar_generation
*/

SELECT
    -- Convert the timestamp into year-month format
    TO_CHAR(timestamp_pvgis, 'YYYY-MM') AS month,

    -- Sum hourly energy to calculate monthly generation
    ROUND(SUM(energy_kwh), 2) AS generation_kwh,

    -- Convert kWh into MWh (1 MWh = 1000 kWh)
    ROUND(SUM(energy_kwh) / 1000, 2) AS generation_mwh

FROM solar_generation

-- Group hourly observations into calendar months
GROUP BY
    DATE_TRUNC('month', timestamp_pvgis),
    TO_CHAR(timestamp_pvgis, 'YYYY-MM')

-- Display months chronologically
ORDER BY month;



/*
QUERY 2: Monthly Capacity Utilization Factor (CUF)

OBJECTIVE:
Calculate monthly generation, specific yield,
and CUF for a 100 kWp solar power plant.

FORMULAS:

Specific Yield (kWh/kWp) =
    Monthly Energy (kWh) / Installed Capacity (kWp)

CUF (%) =
    Monthly Energy (kWh)
    / (Installed Capacity (kW) * Hours in Month)
    * 100

ASSUMPTION:
Each record represents one complete hourly interval.
The dataset contains no missing hours.
*/

SELECT
    -- Extract year and month from the timestamp
    TO_CHAR(timestamp_pvgis, 'YYYY-MM') AS month,

    -- Count hourly observations in each month
    COUNT(*) AS hours_recorded,

    -- Calculate total monthly energy generation
    ROUND(SUM(energy_kwh), 2) AS generation_kwh,

    -- Calculate specific yield for 100 kWp capacity
    ROUND(
        SUM(energy_kwh) / 100,
        2
    ) AS specific_yield_kwh_kwp,

    -- Compare energy with maximum possible generation
    ROUND(
        SUM(energy_kwh) * 100.0
        / (100 * COUNT(*)),
        2
    ) AS cuf_percent

FROM solar_generation

-- Group all observations by month
GROUP BY
    DATE_TRUNC('month', timestamp_pvgis),
    TO_CHAR(timestamp_pvgis, 'YYYY-MM')

ORDER BY month;



/*
QUERY 3: Top 10 Highest Solar Generation Days

OBJECTIVE:
Identify the ten days with the highest modeled
energy production during 2023.

METRICS:
1. Daily generation (kWh)
2. Daily specific yield (kWh/kWp)
3. Daily CUF (%)
4. Maximum hourly modeled power (W)
*/

SELECT
    -- Date of electricity generation
    date_pvgis AS generation_date,

    -- Calculate total energy generated on each day
    ROUND(
        SUM(energy_kwh),
        2
    ) AS daily_generation_kwh,

    -- Calculate daily energy generated per kWp
    ROUND(
        SUM(energy_kwh) / 100,
        2
    ) AS specific_yield_kwh_kwp,

    -- Daily CUF using 24 hours and 100 kW capacity
    ROUND(
        SUM(energy_kwh) * 100.0
        / (100 * 24),
        2
    ) AS daily_cuf_percent,

    -- Find the highest modeled power in each day
    ROUND(
        MAX(power_w),
        2
    ) AS peak_power_w

FROM solar_generation

-- Combine all hourly records belonging to each day
GROUP BY date_pvgis

-- Highest daily generation first
ORDER BY daily_generation_kwh DESC

-- Show only the ten highest-generation days
LIMIT 10;




/*
QUERY 4: Top 10 Lowest Solar Generation Days

OBJECTIVE:
Identify the ten days with the lowest modeled
energy production.

PURPOSE:
Help investigate seasonal and weather-related
variation in solar generation.

NOTE:
Low modeled generation does not necessarily
indicate inverter failure or plant downtime.
*/

SELECT
    -- Date of generation
    date_pvgis AS generation_date,

    -- Total energy generated during the day
    ROUND(
        SUM(energy_kwh),
        2
    ) AS daily_generation_kwh,

    -- Average ambient temperature for the day
    ROUND(
        AVG(ambient_temperature_c),
        2
    ) AS avg_temperature_c

FROM solar_generation

-- Group hourly observations into individual days
GROUP BY date_pvgis

-- Lowest daily generation first
ORDER BY daily_generation_kwh ASC

-- Display the ten lowest-generation days
LIMIT 10;



/*
QUERY 5: Annual Solar Performance Summary

OBJECTIVE:
Validate the imported dataset and calculate
annual solar generation and performance KPIs.

EXPECTED DATA:
Year: 2023
Hourly records: 8760
Calendar days: 365
Plant capacity: 100 kWp

EXPECTED APPROXIMATE RESULTS:
Annual generation: 142685.55 kWh
Specific yield: 1426.86 kWh/kWp
CUF: 16.29%
*/

SELECT
    -- Verify total imported hourly observations
    COUNT(*) AS total_records,

    -- Count the number of distinct calendar days
    COUNT(DISTINCT date_pvgis) AS total_days,

    -- Identify the earliest timestamp
    MIN(timestamp_pvgis) AS first_timestamp,

    -- Identify the latest timestamp
    MAX(timestamp_pvgis) AS last_timestamp,

    -- Calculate total annual solar energy
    ROUND(
        SUM(energy_kwh),
        2
    ) AS annual_generation_kwh,

    -- Annual specific yield = Energy / 100 kWp
    ROUND(
        SUM(energy_kwh) / 100,
        2
    ) AS annual_specific_yield,

    -- Annual CUF using 8760 hours in 2023
    ROUND(
        SUM(energy_kwh) * 100.0
        / (100 * 8760),
        2
    ) AS annual_cuf_percent

FROM solar_generation;
