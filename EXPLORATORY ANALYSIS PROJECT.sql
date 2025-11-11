Select *
From [PortfolioProject ]..CovidDeaths$
order by  3,4 

Select *
From [PortfolioProject ]..CovidVaccinations$
order by  3,4 

Select  Location, date, total_cases, new_cases, Total_deaths, Population
From [PortfolioProject ]..CovidDeaths$
order by 1,2 

-- Looking at total cases vs toatal deaths 
-- Shows  likelihood of dying if you contract covid in your country 

Select  Location, date, total_cases,  Total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From [PortfolioProject ]..CovidDeaths$
where Location like '%states'
order by 1,2 



-- Looking at the total cases vs population 
-- Shows what percentage of population get covid 

Select  Location, date, total_cases,  population, (total_cases/population)*100 InfectedPercentage
From [PortfolioProject ]..CovidDeaths$
where Location like '%states'
order by 1,2 

-- Looking at countries with highest infection rate compared to population 

Select  Location, population, MAX(total_cases) as Highestinfectioncount , Max(total_cases/population)*100 as InfectedPercentage
From [PortfolioProject ]..CovidDeaths$
group by Location, Population
order by InfectedPercentage desc


-- Looking at countries with highest death count per population 

Select  Location,  MAX(cast(total_deaths as int)) as Totaldeathcount
From [PortfolioProject ]..CovidDeaths$
where continent is not NULL 
group by Location, Population
order by Totaldeathcount desc




-- Looking at continents  with highest death count per population 

Select  continent,  MAX(cast(total_deaths as int)) as Totaldeathcount
From [PortfolioProject ]..CovidDeaths$
where continent is not NULL 
group by continent
order by Totaldeathcount desc


-- Looking at GLOBAL NUMBERS 

Select date,  Sum(new_cases) as total_cases , Sum(cast(new_deaths as int )) as total_deaths, Sum(cast(new_deaths as int ))/Sum(new_cases)*100 as DeathPercentage 
From [PortfolioProject ]..CovidDeaths$
where continent is not NULL 
group by date
order by 1,2 


-- Looking at total cases and total deaths 

Select  Sum(new_cases) as total_cases , Sum(cast(new_deaths as int )) as total_deaths, Sum(cast(new_deaths as int ))/Sum(new_cases)*100 as DeathPercentage 
From [PortfolioProject ]..CovidDeaths$
where continent is not NULL 
order by 1,2 

-- Looking at total population vs vaccinations 
with PopvsVac ( Continent, Location, Date, Population, New_vaccinations, RollingPeopleVaccinated)
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, Sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
From [PortfolioProject ]..CovidDeaths$ dea
join [PortfolioProject ]..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not NULL 
)
Select * , (RollingPeopleVaccinated/Population)*100
from PopvsVac






--Temp Table 
drop table if exists #percentPopulationVaccinated 
Create table #percentPopulationVaccinated 
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric, 
New_vaccinations numeric, 
RollingPeopleVaccinated numeric
)

Insert into #percentPopulationVaccinated 
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, Sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
From [PortfolioProject ]..CovidDeaths$ dea
join [PortfolioProject ]..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date

Select * , (RollingPeopleVaccinated/Population)*100
from #percentPopulationVaccinated 



-- Creating view to store data for later visualizations 

create view percentPopulationVaccinated as 
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, Sum(convert(int,vac.new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
From [PortfolioProject ]..CovidDeaths$ dea
join [PortfolioProject ]..CovidVaccinations$ vac
	on dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not NULL
