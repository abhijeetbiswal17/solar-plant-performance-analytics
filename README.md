# Solar Power Plant Performance Analytics

## Project Overview

This project analyzes the performance of a hypothetical **100 kWp solar PV power plant in Bhubaneswar, Odisha, India**, using hourly solar generation data modeled by PVGIS for the year 2023.

The objective is to evaluate solar generation, plant performance, Capacity Utilization Factor (CUF), specific yield and unusually low-generation days using SQL, Python and Power BI.

**Important:** This project uses modeled PVGIS data, not actual inverter, SCADA or plant-monitoring measurements.

## Business Objectives

- Analyze daily, monthly and annual solar energy generation.
- Calculate key solar plant performance indicators.
- Evaluate monthly Capacity Utilization Factor (CUF).
- Identify unusually low-generation days using statistical analysis.
- Build an interactive Power BI dashboard.
- Convert raw energy data into useful operational insights.

## Tools and Technologies

| Technology | Application |
|---|---|
| PostgreSQL | Data storage, SQL queries and analytical views |
| Python | Data cleaning, analysis and anomaly detection |
| Pandas | Data manipulation and aggregation |
| Jupyter Notebook | Exploratory data analysis |
| Power BI | Interactive dashboard and visualization |
| Excel / CSV | Data exchange and reporting |

## Dataset

- Location: Bhubaneswar, Odisha, India
- System capacity: 100 kWp
- Analysis period: January–December 2023
- Data frequency: Hourly
- Total records: 8,760
- Data source: PVGIS modeled solar generation data

## Project Workflow

1. **Data Collection:** Obtained hourly modeled solar generation data from PVGIS.
2. **Data Storage:** Imported the dataset into PostgreSQL.
3. **SQL Analysis:** Created daily and monthly performance views.
4. **Python Analysis:** Performed data validation, aggregation and statistical anomaly detection.
5. **Anomaly Detection:** Identified unusually low-generation days using regression residuals below two standard deviations.
6. **Power BI:** Developed an interactive three-page performance dashboard.
7. **Reporting:** Exported the final dashboard as a PDF.

## Key Performance Indicators

| KPI | Result |
|---|---:|
| Annual Energy Generation | 142.69 MWh |
| Specific Yield | 1,426.86 kWh/kWp |
| Annual CUF | 16.29% |
| Average Daily Generation | 390.92 kWh/day |
| Total Days Analyzed | 365 |
| Normal Days | 350 |
| Unusually Low Days | 15 |

## Power BI Dashboard

### Page 1 – Solar Generation Overview
- Annual generation KPI
- Specific yield
- Annual CUF
- Average daily generation
- Monthly solar generation analysis

### Page 2 – Solar Performance Analysis
- Monthly CUF trend
- Daily solar generation trend
- Performance variation throughout the year

### Page 3 – Solar Anomaly Analysis
- Total, normal and unusually low days
- PVGIS generation vs model-estimated generation
- Anomaly details table
- Statistical anomaly highlighting

## SQL Analysis

Created the following PostgreSQL analytical views:

- `vw_solar_daily_performance`
- `vw_solar_monthly_performance`

These views support daily and monthly performance reporting.

## Python Analysis

The Jupyter Notebook includes:

- Data loading and validation
- Daily and monthly aggregation
- Performance KPI calculations
- Regression-based expected generation
- Residual analysis
- Statistical anomaly classification
- CSV exports for Power BI

## Key Insights

- The modeled 100 kWp system generated approximately 142.69 MWh during 2023.
- Annual specific yield was approximately 1,426.86 kWh/kWp.
- Annual CUF was approximately 16.29%.
- Statistical analysis classified 15 days as unusually low-generation days.
- The anomaly flags identify deviations from modeled expectations; they do not confirm equipment failures or actual plant downtime.

## Project Files

- `02_solar_sql_python_analysis.ipynb` – SQL and Python analysis notebook.
- `data/processed/solar_daily_powerbi.csv` – Daily performance data.
- `data/processed/solar_monthly_powerbi.csv` – Monthly performance data.
- `data/processed/solar_anomalies_powerbi.csv` – Daily anomaly analysis.
- `Solar_Plant_Performance_Dashboard.pbix` – Power BI report.
- `Solar_Plant_Performance_Analytics.pdf` – Exported dashboard report.

## Skills Demonstrated

- SQL querying and data aggregation
- PostgreSQL database management
- Python data analysis
- Pandas data manipulation
- Statistical analysis and anomaly detection
- Power BI dashboard development
- Data validation and business reporting
- Solar energy performance analytics

## Conclusion

This project demonstrates how SQL, Python and Power BI can be combined to transform modeled solar energy data into meaningful performance indicators and interactive analytical reports.

It showcases the application of data analytics techniques to the renewable energy sector, particularly solar power plant performance monitoring.

## Power BI Dashboard Preview

### Page 1 – Solar Generation Overview
![Solar Generation Overview](screenshots/page-1-solar-generation-overview.png)

### Page 2 – Solar Performance Analysis
![Solar Performance Analysis](screenshots/page-2-solar-performance-analysis.png)

### Page 3 – Solar Anomaly Analysis
![Solar Anomaly Analysis](screenshots/page-3-solar-anomaly-analysis.png)

## Project Report
[View the PDF Dashboard Report](Solar_Plant_Performance_Analytics.pdf)
---
- `sql/` – PostgreSQL scripts for database preparation, daily and monthly performance analysis, and analytical views.
- `data/processed/` – Processed datasets used in Power BI.
- `screenshots/` – Dashboard screenshots.
**Author:** Abhijeet Biswal  
**Domain:** Solar Energy Analytics | Data Analytics  
**Tools:** PostgreSQL | Python | Power BI | Excel
