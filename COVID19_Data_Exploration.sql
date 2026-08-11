USE PortfolioProject;
GO

-- ==========================================================================================
-- COVID-19 DATA EXPLORATION & VACCINATION ANALYSIS USING SQL
-- Author: Ripu Daman 
-- Tools: SQL Server, SSMS
-- Description: Exploratory analysis of global COVID-19 cases, deaths, testing,
--              healthcare indicators, and vaccination rollout using SQL Server.
-- ==========================================================================================

-- Q1: What was the reported Case Fatality Rate (CFR) among confirmed COVID-19 cases in each country?
-- Insight: The Case Fatality Rate (CFR) shows the percentage of reported COVID-19 cases that resulted in death, allowing comparison of reported case-fatality levels across countries.

SELECT 
    location, 
    date, 
    total_cases, 
    ISNULL(total_deaths, 0) as total_deaths, 
    ISNULL(total_deaths * 100.0 / NULLIF(total_cases, 0),0)as deathPercentage 
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;


-- Q2: What percentage of each country's population was recorded as having COVID-19 over time?
-- Insight: Shows how widespread COVID-19 was relative to the population of each country over time.

SELECT 
    location, 
    date, 
    population, 
    total_cases, 
    (total_cases * 1.0 / population) * 100 as PercentPopulationInfected
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
ORDER BY location, date;


-- Q3: What are the absolute global numbers for total cases, total deaths, and the overall global death percentage?
-- Insight: Provides a high-level summary of the pandemic's total global scale and baseline lethality.

SELECT 
    SUM(new_cases) as TotalGlobalCases, 
    SUM(cast(new_deaths as int)) as TotalGlobalDeaths, 
    (SUM(cast(new_deaths as int)) * 1.0 / SUM(new_cases)) * 100 as GlobalCaseFatalityRate
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL;


-- Q4: What is the total death count for each continent?
-- Insight: Breaks down cumulative mortality by geographic region. 

SELECT 
    location as ContinentName, 
    SUM(cast(new_deaths as int)) as TotalDeathCount
FROM dbo.CovidDeaths
WHERE continent IS NULL 
    AND location NOT LIKE '%income%' 
    AND location NOT IN ('World', 'European Union', 'International')
GROUP BY location
ORDER BY TotalDeathCount DESC;


-- Q5: Which countries have the highest infection rate compared to their population?
-- Insight: Identifies countries where confirmed COVID-19 cases represented the largest share of their population.
SELECT 
    location, 
    population, 
    MAX(total_cases) as HighestInfectionCount,  
    MAX((total_cases * 1.0 / population)) * 100 as PercentPopulationInfected
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;


-- Q6: Which countries have suffered the highest total death count per capita?
-- Insight: Identifies countries where confirmed COVID-19 cases represented the largest share of their population.

SELECT 
    location,
    MAX(cast(total_deaths as int)) as TotalDeathCount,
    MAX((total_deaths * 1.0 / population)) * 100 as PercentPopulationDead
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY PercentPopulationDead DESC; 


-- Q7: What is the day-by-day progression of global new cases versus global new deaths?
-- Insight: Tracks the global chronological velocity of the pandemic, exposing the exact dates of worldwide peak transmission waves.

SELECT 
    date,
    ISNULL(SUM(new_cases), 0) as DailyGlobalNewCases,
    ISNULL(SUM(cast(new_deaths as int)), 0) as DailyGlobalNewDeaths,
    CASE 
        WHEN SUM(new_cases) = 0 THEN 0
        ELSE CAST((SUM(cast(new_deaths as int)) * 1.0 / SUM(new_cases)) * 100 AS DECIMAL(5,2))
    END as DailyGlobalDeathPercentage
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY date
ORDER BY date;


-- Q8: What was the cumulative number of vaccinations administered in each country over time?
-- Insight: Tracks the cumulative volume of vaccinations administered across countries throughout the rollout.

SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations,
    SUM(CONVERT(bigint, vac.new_vaccinations)) OVER (
        PARTITION BY CAST(dea.location AS varchar(100)) 
        ORDER BY CAST(dea.location AS varchar(100)), CONVERT(date, dea.date)
    ) as RollingPeopleVaccinated
FROM dbo.CovidDeaths dea
JOIN dbo.CovidVaccinations vac
    ON CAST(dea.location AS varchar(100)) = CAST(vac.location AS varchar(100))
    AND CONVERT(date, dea.date) = CONVERT(date, vac.date)
WHERE dea.continent IS NOT NULL
ORDER BY CAST(dea.location AS varchar(100)), CONVERT(date, dea.date);


-- Q9: What percentage of a country's population has received vaccinations over time?
-- Insight: Normalizes the vaccination data using a Common Table Expression (CTE) to compare rollout coverage across countries.

WITH PopulationVaccinatedCTE (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
AS
(
SELECT 
    dea.continent, 
    dea.location, 
    dea.date, 
    dea.population, 
    vac.new_vaccinations,
    SUM(CONVERT(bigint, vac.new_vaccinations)) OVER (
        PARTITION BY CAST(dea.location AS varchar(100)) 
        ORDER BY CAST(dea.location AS varchar(100)), CONVERT(date, dea.date)
    ) as RollingPeopleVaccinated
FROM dbo.CovidDeaths dea
JOIN dbo.CovidVaccinations vac
    ON CAST(dea.location AS varchar(100)) = CAST(vac.location AS varchar(100))
    AND CONVERT(date, dea.date) = CONVERT(date, vac.date)
WHERE dea.continent IS NOT NULL
)
SELECT *, 
    CAST((RollingPeopleVaccinated * 1.0 / Population) * 100 AS DECIMAL(5,2)) as PercentPopulationVaccinated
FROM PopulationVaccinatedCTE
ORDER BY CAST(Location AS varchar(100)), CONVERT(date, Date);


-- Q10: What was the daily COVID-19 test positivity rate across countries?
-- Insight: Measures the proportion of daily COVID-19 tests returning positive, helping identify periods of higher detected transmission.

SELECT 
    CAST(location AS varchar(100)) as Location,
    CONVERT(date, date) as Date,
    ISNULL(new_tests, 0) as DailyNewTests,
    ISNULL(new_cases, 0) as DailyNewCases,
    CASE 
        WHEN new_tests = 0 THEN 0
        ELSE CAST((new_cases * 1.0 / new_tests) * 100 AS DECIMAL(18,2)) 
    END as TestPositivityRate
FROM dbo.CovidDeaths 
WHERE continent IS NOT NULL AND new_tests IS NOT NULL
ORDER BY CAST(location AS varchar(100)), CONVERT(date, date);


-- Q11: What percentage of hospitalized COVID-19 patients were receiving intensive care?
-- Insight: Uses NULLIF to safely prevent division-by-zero errors when calculating healthcare strain.

SELECT 
    CAST(location AS varchar(100)) as Location,
    CONVERT(date, date) as Date,
    total_cases,
    ISNULL(icu_patients, 0) as ICUPatients,
    ISNULL(hosp_patients, 0) as HospitalPatients,
    CAST((icu_patients * 1.0 / NULLIF(hosp_patients, 0)) * 100 AS DECIMAL(18,2)) as ICUPercentageOfHospitalized
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL 
  AND (icu_patients IS NOT NULL OR hosp_patients IS NOT NULL)
ORDER BY CAST(location AS varchar(100)), CONVERT(date, date);


-- Q12: What are the absolute total cases and deaths summarized strictly by Continent?
-- Insight: Provides clean aggregated data structures ideal for executive-level dashboard cards.

SELECT 
    CAST(location AS varchar(100)) as ContinentName, 
    MAX(CAST(total_deaths AS int)) as TotalDeathCount,
    MAX(CAST(total_cases AS bigint)) as TotalCaseCount
FROM dbo.CovidDeaths
WHERE continent IS NULL
  AND CAST(location AS varchar(100)) NOT LIKE '%income%'
  AND CAST(location AS varchar(100)) NOT IN ('World', 'European Union', 'International')
GROUP BY CAST(location AS varchar(100))
ORDER BY TotalDeathCount DESC;


-- Q13: On which specific dates did individual countries hit their highest single-day case spike?
-- Insight: Pinpoints the peak pandemic moments globally using a window partitioning ranking strategy.

WITH PeakCasesCTE AS (
    SELECT 
        CAST(location AS varchar(100)) as Location,
        CONVERT(date, date) as Date,
        CAST(new_cases AS int) as DailyNewCases,
        MAX(CAST(new_cases AS int)) OVER(PARTITION BY CAST(location AS varchar(100))) as MaxSingleDaySpike
    FROM dbo.CovidDeaths
    WHERE continent IS NOT NULL
)
SELECT 
    Location,
    Date as PeakSpikeDate,
    DailyNewCases as PeakSingleDayCases
FROM PeakCasesCTE
WHERE DailyNewCases = MaxSingleDaySpike AND MaxSingleDaySpike > 0
ORDER BY PeakSingleDayCases DESC;


-- Q14: How does COVID-19 mortality vary across countries with different median ages?
-- Insight: Explores whether countries with older populations also experienced higher COVID-19 mortality relative to population size.

SELECT 
    CAST(location AS varchar(100)) as Location,
    population,
    median_age,
    MAX(cast(total_deaths as int)) as TotalDeathCount,
    MAX((total_deaths * 1.0 / population)) * 100 as PercentPopulationDead
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL AND median_age IS NOT NULL
GROUP BY CAST(location AS varchar(100)), population, median_age
ORDER BY PercentPopulationDead DESC;


-- Q15: Finding the exact dates when countries achieved key vaccination milestones (10%, 25%, 50%)
-- Insight: Identifies when countries reached key vaccination coverage milestones, enabling comparison of rollout progress across countries.

WITH VaccinationProgress AS (
    SELECT 
        CAST(dea.continent AS varchar(100)) as continent,
        CAST(dea.location AS varchar(100)) as location,
        CONVERT(date, dea.date) as date,
        dea.population,
        CAST(vac.people_vaccinated AS bigint) as people_vaccinated,
        ((CAST(vac.people_vaccinated AS bigint) * 1.0) / dea.population) * 100 as PercentVaccinated
    FROM dbo.CovidDeaths dea
    JOIN dbo.CovidVaccinations vac
        ON CAST(dea.location AS varchar(100)) = CAST(vac.location AS varchar(100))
        AND CONVERT(date, dea.date) = CONVERT(date, vac.date)
    WHERE dea.continent IS NOT NULL
),
MilestoneDates AS (
    SELECT 
        location,
        population,
        MIN(CASE WHEN PercentVaccinated >= 10 THEN date END) as Hit_10_Percent_Date,
        MIN(CASE WHEN PercentVaccinated >= 25 THEN date END) as Hit_25_Percent_Date,
        MIN(CASE WHEN PercentVaccinated >= 50 THEN date END) as Hit_50_Percent_Date
    FROM VaccinationProgress
    GROUP BY location, population
)
SELECT * 
FROM MilestoneDates
WHERE Hit_10_Percent_Date IS NOT NULL
ORDER BY Hit_50_Percent_Date ASC, Hit_25_Percent_Date ASC;


-- Q16: How did daily new COVID-19 cases evolve alongside cumulative vaccination levels?
-- Insight: Creates a time-series dataset for exploring case trends alongside vaccination rollout progression.

SELECT 
    CAST(dea.location AS varchar(100)) as Location,
    CONVERT(date, dea.date) as Date,
    ISNULL(dea.new_cases, 0) as DailyNewCases,
    ISNULL(CAST(vac.total_vaccinations AS bigint), 0) as CumulativeVaccinationsDistributed
FROM dbo.CovidDeaths dea
JOIN dbo.CovidVaccinations vac
    ON CAST(dea.location AS varchar(100)) = CAST(vac.location AS varchar(100))
    AND CONVERT(date, dea.date) = CONVERT(date, vac.date)
WHERE dea.continent IS NOT NULL
ORDER BY CAST(dea.location AS varchar(100)), CONVERT(date, dea.date);


-- Q17: How does COVID-19 infection prevalence vary across countries with different population densities?
-- Insight: Explores whether countries with higher population density also recorded a larger share of their population as infected.

SELECT 
    CAST(location AS varchar(100)) as Location,
    population,
    population_density,
    MAX(total_cases) as TotalInfectionCount,
    CAST((MAX(total_cases) * 1.0 / population) * 100 AS DECIMAL(18,2)) as PercentPopulationInfected
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL AND population_density IS NOT NULL
GROUP BY CAST(location AS varchar(100)), population, population_density
ORDER BY population_density DESC;


-- Q18: How does COVID-19 mortality vary across countries with different cardiovascular disease mortality rates?
-- Insight: Explores differences in COVID-19 mortality across countries with varying cardiovascular disease mortality rates.

SELECT 
    CAST(location AS varchar(100)) as Location,
    cardiovasc_death_rate,
    MAX(CAST(total_deaths as int)) as TotalCovidDeaths,
    MAX(total_cases) as TotalCovidCases
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL AND cardiovasc_death_rate IS NOT NULL
GROUP BY CAST(location AS varchar(100)), cardiovasc_death_rate
ORDER BY cardiovasc_death_rate DESC;


-- Q19: How does hospital bed capacity vary across countries with different GDP per capita levels?
-- Insight: Explores differences in healthcare capacity across countries with varying levels of economic resources.

SELECT 
    CAST(location AS varchar(100)) as Location,
    gdp_per_capita,
    hospital_beds_per_thousand,
    MAX(total_cases) as TotalCasesRecorded
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL 
  AND gdp_per_capita IS NOT NULL 
  AND hospital_beds_per_thousand IS NOT NULL
GROUP BY CAST(location AS varchar(100)), gdp_per_capita, hospital_beds_per_thousand
ORDER BY gdp_per_capita DESC;


-- Q20: Comprehensive macro snapshot of the global pandemic metrics by country.
-- Insight: Provides a consolidated country-level snapshot of key COVID-19 metrics for downstream analysis and visualization.

SELECT 
    CAST(location AS varchar(100)) as Location,
    population,
    MAX(total_cases) as TotalCases,
    MAX(CAST(total_deaths as int)) as TotalDeaths,
    MAX(CAST(total_cases as bigint)) * 1.0 / population * 100 as FinalInfectionRate,
    MAX(CAST(total_deaths as int)) * 1.0 / NULLIF(MAX(total_cases), 0) * 100 as FinalCaseFatalityRate
FROM dbo.CovidDeaths
WHERE continent IS NOT NULL
GROUP BY CAST(location AS varchar(100)), population    
ORDER BY TotalCases DESC;