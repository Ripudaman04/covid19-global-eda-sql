# Global COVID-19 Data Exploration & Exploratory Data Analysis (EDA)

## 📌 Project Overview

This project presents a comprehensive exploratory data analysis (EDA) of the global COVID-19 pandemic using **SQL Server (T-SQL)**.

The analysis uses COVID-19 cases, deaths, population, testing, and vaccination data to uncover meaningful patterns and trends across countries and regions, with a focused analysis of India.

The project consists of **21 targeted analytical questions**, designed to demonstrate practical SQL skills while transforming raw public-health data into meaningful insights.

The analysis can also serve as a foundation for further data visualization and reporting using tools such as **Power BI** or **Tableau**.

---

## 🛠️ Tech Stack & Technical Skills Demonstrated

* **Database:** Microsoft SQL Server
* **Environment:** SQL Server Management Studio (SSMS)
* **SQL Dialect:** T-SQL
* **Data Sources:** COVID-19 deaths/cases dataset and vaccination dataset

### SQL Concepts Applied

* Data aggregation and grouping
* Filtering and conditional logic
* `CASE` statements
* Aggregate functions
* `JOIN` operations
* Common Table Expressions (CTEs)
* Window functions
* `PARTITION BY`
* `ORDER BY`
* `LAG()`
* Rolling calculations
* Date-based analysis
* `CAST()` and `CONVERT()`
* `ISNULL()`
* `NULLIF()`
* Subqueries
* Percentage and ratio calculations
* Data validation and handling of NULL values

---

## 🔍 Analytical Areas Covered

The 21 analytical questions are organized into four major areas:

### 1. Foundational Global & Regional Metrics

This section establishes the global and regional baseline of the pandemic.

Key analysis includes:

* Global COVID-19 cases and deaths
* Overall Case Fatality Rate (CFR)
* Death counts by continent
* Countries with the highest infection rates relative to population
* Countries with the highest death counts per capita
* Global daily cases versus daily deaths

---

### 2. Country-Level Deep Dive — Focus on India

This section provides a detailed analysis of India's COVID-19 progression.

Key analysis includes:

* Daily Case Fatality Rate (CFR)
* Percentage of India's population infected
* India's highest daily case count
* Time taken to reach major cumulative case milestones
* Average daily cases and deaths
* Country-level COVID-19 trends and impact

---

### 3. Advanced Time-Series & Analytical Analysis

This section focuses on deeper time-series analysis and demonstrates more advanced SQL techniques.

Key analysis includes:

* Rolling 7-day moving averages
* Day-over-day growth analysis using `LAG()`
* Country-level peak periods
* Sustained periods of high daily cases
* Identification of negative case/death values representing data corrections
* Time-based trend and volatility analysis

---

### 4. Vaccination Rollout & Population Impact

This section combines the COVID-19 deaths/cases dataset with the vaccination dataset.

Key analysis includes:

* Rolling vaccination totals
* Vaccination progress relative to population
* Major vaccination milestones
* Vaccination acceleration across countries
* Population-level vaccination comparisons

This section demonstrates the use of **JOINs, CTEs, window functions, and cumulative calculations** to analyze vaccination progress over time.

---

## 📊 Sample Query Highlight

The following example demonstrates how SQL can be used to calculate cumulative vaccination progress by combining two datasets and applying a window function.

```sql
WITH PopulationVaccinatedCTE
(
    Continent,
    Location,
    Date,
    Population,
    New_Vaccinations,
    RollingPeopleVaccinated
)
AS
(
    SELECT 
        dea.continent,
        dea.location,
        dea.date,
        dea.population,
        vac.new_vaccinations,

        SUM(CONVERT(bigint, vac.new_vaccinations)) OVER
        (
            PARTITION BY dea.location
            ORDER BY dea.date
        ) AS RollingPeopleVaccinated

    FROM dbo.CovidDeaths dea

    JOIN dbo.CovidVaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date

    WHERE dea.continent IS NOT NULL
)

SELECT
    *,
    CAST(
        (RollingPeopleVaccinated * 1.0 / Population) * 100
        AS DECIMAL(5,2)
    ) AS PercentPopulationVaccinated

FROM PopulationVaccinatedCTE

ORDER BY Location, Date;
```

### What this query demonstrates

* Joining two related datasets
* Creating a CTE
* Using a window function
* Calculating a rolling vaccination total
* Comparing vaccination progress with population
* Converting and formatting numerical results
* Filtering out regional reporting anomalies

---

## 🧠 Analytical Approach

The project focuses not only on writing SQL syntax, but on using SQL to answer meaningful analytical questions.

Each query is designed around a specific analytical objective and is accompanied by an interpretation of what the resulting data can reveal.

The analysis therefore follows the general process:

**Raw Data → SQL Analysis → Analytical Insight → Potential Visualization**

---

## 📁 Project Files

* `COVID19_SQL_Data_Exploration.sql` — Contains the complete SQL analysis and all 21 analytical queries.

---

## 🎯 Key Learning Outcomes

Through this project, I strengthened my practical understanding of:

* Exploratory Data Analysis using SQL
* Writing analytical queries
* Working with large time-series datasets
* Combining multiple datasets using JOINs
* Applying CTEs and window functions
* Performing population-based calculations
* Analyzing trends over time
* Translating numerical results into analytical insights
* Handling NULL values and data-quality issues

---

## 👤 Author

**Ripudaman**

Aspiring Data Analyst | SQL | Excel | Power BI
