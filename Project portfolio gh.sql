
SELECT *
FROM PortfolioProject..CovidDeaths
where continent is not null
order by 3,4

SELECT *
FROM PortfolioProject..Covidvaccination
order by 3,4

/*SELECT DATA THAT WE ARE GOING TO BE USING */

SELECT Location ,date, total_cases,new_cases,total_deaths,population
FROM PortfolioProject..CovidDeaths
order by 1,2

/* LOOKING AT TOTAL CASES VS TOTAL DEATHS*/
SELECT Location ,date, total_cases,total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
FROM PortfolioProject..CovidDeaths
where Location like '%states%'
and continent is not null
order by 1,2


--------LOOKING AT THE TOTAL CASES VS POPULATION
/*Shoes what percentage of population got covid */
SELECT Location ,date,population, total_cases,(total_cases/population)*100 as Percentagepopulation
FROM PortfolioProject..CovidDeaths
--where Location like '%states%'
order by 1,2


-------lookin at countries with highest infection rate compare to population
SELECT Location ,population, max(total_cases)as Highestinfectioncount,
max((total_cases/population))*100 as Percentagepopulationinfected
FROM PortfolioProject..CovidDeaths
--where Location like '%states%'
group by location,population
order by Percentagepopulationinfected desc


--------Showing the countries with highest death count per population
---cast is same as int but it is easier to do with it
SELECT Location ,max(cast(total_deaths as int)) as Totaldeathcount
FROM PortfolioProject..CovidDeaths
--where Location like '%states%'
where continent is not null
group by location
order by Totaldeathcount desc


---Let's break things down by continent
/*----showing the continet with the heighest death counts*/
SELECT continent ,max(cast(total_deaths as int)) as Totaldeathcount
FROM PortfolioProject..CovidDeaths
--where Location like '%states%'
where continent is not null
group by continent
order by Totaldeathcount desc
/* this is showin not the accurate value of daeths 
because some error or miss calcualtion 
continent north america shows exact value of uniteded satets 
which is not correct */

-----let's do it with location 
SELECT Location ,max(cast(total_deaths as int)) as Totaldeathcount
FROM PortfolioProject..CovidDeaths
--where Location like '%states%'
where continent is null
group by location
order by Totaldeathcount desc



----we want to calaculate everything for the across the 
---entire world
/*GLOBAL NUMBERS */
SELECT date, total_cases,total_deaths,(total_deaths/total_cases)*100 as DeathPercentage
FROM PortfolioProject..CovidDeaths
--where Location like '%states%'
where continent is not null
group by date
order by 1,2
/*THIS GIVES AN ERROR BECAUSE WE DIDN'T ADD THE 
AGGREGATE FUNCTION 
SO ADD AGGREGATE FUNCTION */

---------------AFTER ADDING AGGREGATE FUNCTION
SELECT sum(new_cases) total_cases,sum(cast(new_deaths as int)) total_deaths,sum(cast (new_deaths as int))/sum(new_cases)*100 as
deathpercentage
FROM PortfolioProject..CovidDeaths
--where Location like '%states%'
where continent is not null
--group by date
order by 1,2


--------------------------LOOKING AT TOTAL POPULATION VS VACCINATION
---SUM(cast(va.new_vaccinations as int))
/*---instead of this we can use SUM(CONVERT(INT,VA.NEW_VACCINATIONS)) */

select de.continent,de.location,de.date,de.population, va.new_vaccinations
,sum(cast(va.new_vaccinations as int)) over (partition by de.location ORDER BY de.location,
de.date) as Rollingpeoplevaccinated 
----------(Rollingpeoplevaccinated/population)*100
FROM PortfolioProject..CovidDeaths de
join PortfolioProject..Covidvaccination va
on de.location = va.location
and de.date=va.date
where de.continent is not null
order by 2,3

----------(Rollingpeoplevaccinated/population)*100
/* we cant use this as we just aliase the column name in this table
so we need to use CTEs OR TEMP TABLES TO DO THIS CALCILATIONS*/
--------------------USE CTEs

with PopvsVac(Continent,location,date,population,new_vaccinations,Rollingpeoplevaccinated)
as
(
select de.continent,de.location,de.date,de.population, va.new_vaccinations
,sum(cast(va.new_vaccinations as int)) over (partition by de.location ORDER BY de.location,
de.date) as Rollingpeoplevaccinated 
----------(Rollingpeoplevaccinated/population)*100
FROM PortfolioProject..CovidDeaths de
join PortfolioProject..Covidvaccination va
on de.location = va.location
and de.date=va.date
where de.continent is not null
--order by 2,3
)
select *,(Rollingpeoplevaccinated/population)*100
from PopvsVac



-------------temp tables using
drop table if exists #PercentagePopulationVaccinated
create table #PercentagePopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
 Rollingpeoplevaccinated numeric
 )
insert into #PercentagePopulationVaccinated
select de.continent,de.location,de.date,de.population, va.new_vaccinations
,sum(cast(va.new_vaccinations as int)) over (partition by de.location ORDER BY de.location,
de.date) as Rollingpeoplevaccinated 
----------(Rollingpeoplevaccinated/population)*100
FROM PortfolioProject..CovidDeaths de
join PortfolioProject..Covidvaccination va
on de.location = va.location
and de.date=va.date
--where de.continent is not null
--order by 2,3

select *,(Rollingpeoplevaccinated/population)*100
from #PercentagePopulationVaccinated



-------Creating view to store data for later visualization

create view PercentagePopulationVaccinated as
select de.continent,de.location,de.date,de.population, va.new_vaccinations
,sum(cast(va.new_vaccinations as int)) over (partition by de.location ORDER BY de.location,
de.date) as Rollingpeoplevaccinated 
----------(Rollingpeoplevaccinated/population)*100
FROM PortfolioProject..CovidDeaths de
join PortfolioProject..Covidvaccination va
on de.location = va.location
and de.date=va.date
where de.continent is not null
--order by 2,3

select *
from PercentagePopulationVaccinated

/*AT LAST SAVE CALL THE THINGS IN GITHUB */