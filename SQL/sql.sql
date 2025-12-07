USE PublicLibraryDB;

-- Check a few rows
SELECT * FROM libraries LIMIT 10;

-- Check total number of rows
SELECT COUNT(*) AS TotalLibraries FROM libraries;

-- Q1. Display all library records.
SELECT * FROM libraries;

-- Q2. Display library name and county.
SELECT LibraryName, County FROM libraries;

-- Q3. Show the number of libraries in the dataset.
SELECT COUNT(*) AS TotalLibraries FROM libraries;

-- Q4. List all distinct counties.
SELECT DISTINCT County FROM libraries;

-- Q5. Show all libraries located in Hartford county.
SELECT * FROM libraries WHERE County = 'Hartford';

-- Q6. List libraries sorted by highest visits.
SELECT LibraryName, TotalLibraryVisits 
FROM libraries ORDER BY TotalLibraryVisits DESC;

-- Q7. Display libraries with more than 50,000 circulations.
SELECT LibraryName FROM libraries WHERE TotalCirculation > 50000;

-- Q8. Top 10 libraries with highest registered borrowers.
SELECT LibraryName, RegisteredBorrowers 
FROM libraries ORDER BY RegisteredBorrowers DESC LIMIT 10;

-- Q9. Find average visits per capita.
SELECT AVG(VisitsPerCapita) AS AvgVisitsPerCapita FROM libraries;

-- Q10. Find libraries where more than 60% residents have library cards.
SELECT LibraryName FROM libraries 
WHERE PercentResidentsCard > 60;

-- Q11. Display libraries where the population served is zero.
SELECT LibraryName FROM libraries WHERE PopulationServiceArea = 0;

-- Q12. Show library names starting with 'A'.
SELECT LibraryName FROM libraries WHERE LibraryName LIKE 'A%';

-- Q13. Libraries with more than 20,000 reference questions.
SELECT * FROM libraries WHERE ReferenceQuestions > 20000;

-- Q14. List libraries with collection size below 10,000.
SELECT LibraryName FROM libraries WHERE TotalCollection < 10000;

-- Q15. Top 10 libraries with the highest operating expenditure.
SELECT LibraryName, OperatingExpenditure
FROM libraries ORDER BY OperatingExpenditure DESC LIMIT 10;


---------------------------------------------------------
-- ⭐ INTERMEDIATE QUERIES (Q16 – Q30)
---------------------------------------------------------

-- Q16. Count libraries in each county.
SELECT County, COUNT(*) AS LibrariesCount 
FROM libraries GROUP BY County;

-- Q17. Show average operating income per county.
SELECT County, AVG(OperatingIncome) AS AvgIncome
FROM libraries GROUP BY County;

-- Q18. Display visit ratio (visits / population), avoid division by zero.
SELECT LibraryName, 
       CASE WHEN PopulationServiceArea = 0 THEN NULL
            ELSE TotalLibraryVisits / PopulationServiceArea
       END AS VisitRatio
FROM libraries ORDER BY VisitRatio DESC;

-- Q19. Show libraries with operating income between 5–10 lakh.
SELECT * FROM libraries
WHERE OperatingIncome BETWEEN 500000 AND 1000000;

-- Q20. Find the largest circulation library per county.
SELECT County, MAX(TotalCirculation) AS MaxCirc
FROM libraries GROUP BY County;

-- Q21. Libraries where registered borrowers are over 50% of population.
SELECT LibraryName FROM libraries
WHERE RegisteredBorrowers > PopulationServiceArea * 0.5;

-- Q22. Top 5 libraries by number of programs.
SELECT LibraryName, TotalPrograms
FROM libraries ORDER BY TotalPrograms DESC LIMIT 5;

-- Q23. Find libraries with non-null internet use.
SELECT LibraryName FROM libraries WHERE InternetUse IS NOT NULL;

-- Q24. Count libraries listed for each fiscal year.
SELECT FiscalYear, COUNT(*) FROM libraries GROUP BY FiscalYear;

-- Q25. Find libraries with high population but low visits.
SELECT LibraryName
FROM libraries
WHERE PopulationServiceArea > 20000 AND TotalLibraryVisits < 10000;

-- Q26. Show top 10 libraries by attendance.
SELECT LibraryName, TotalAttendance
FROM libraries ORDER BY TotalAttendance DESC LIMIT 10;

-- Q27. Show libraries with card percentage < 30%.
SELECT LibraryName FROM libraries WHERE PercentResidentsCard < 30;

-- Q28. Find libraries with more than 100 programs.
SELECT * FROM libraries WHERE TotalPrograms > 100;

-- Q29. Find counties where total tax appropriation > 5 million.
SELECT County, SUM(TaxAppropriation) AS TotalTax
FROM libraries GROUP BY County
HAVING TotalTax > 5000000;

-- Q30. Total salary expenditure by county.
SELECT County, SUM(SalaryExpenditure) AS TotalSalary
FROM libraries GROUP BY County;


---------------------------------------------------------
-- ⭐ ADVANCED QUERIES (Q31 – Q50)
---------------------------------------------------------

-- Q31. Find library with maximum operating income.
SELECT LibraryName 
FROM libraries 
WHERE OperatingIncome = (SELECT MAX(OperatingIncome) FROM libraries);

-- Q32. Display top 5 counties by total circulation using CTE.
WITH CountyCirc AS (
    SELECT County, SUM(TotalCirculation) AS TotalCirc
    FROM libraries GROUP BY County
)
SELECT * FROM CountyCirc ORDER BY TotalCirc DESC LIMIT 5;

-- Q33. Rank libraries by total visits (Window Function).
SELECT LibraryName, TotalLibraryVisits,
RANK() OVER (ORDER BY TotalLibraryVisits DESC) AS VisitRank
FROM libraries;

-- Q34. Dense rank based on collection size.
SELECT LibraryName, TotalCollection,
DENSE_RANK() OVER (ORDER BY TotalCollection DESC) AS CollectionRank
FROM libraries;

-- Q35. Moving average of visits over previous 5 libraries (current + 4 preceding).
SELECT LibraryName, FiscalYear, TotalLibraryVisits,
AVG(TotalLibraryVisits) OVER (
  ORDER BY FiscalYear ROWS 4 PRECEDING
) AS MovingAvg
FROM libraries;

-- Q36. Index to optimize searching by county.
CREATE INDEX idx_county ON libraries(County);

-- Q37. Index for fast lookup by population.
CREATE INDEX idx_population_service ON libraries(PopulationServiceArea);

-- Q38. Create view for high performing libraries.
CREATE OR REPLACE VIEW HighPerformingLibraries AS
SELECT LibraryName, County, TotalLibraryVisits
FROM libraries
WHERE TotalLibraryVisits > 100000;

-- Q39. Display data from the view.
SELECT * FROM HighPerformingLibraries;

-- Q40. Create a function to categorize card percentage.
DELIMITER $$
CREATE FUNCTION CardCategory(pct DECIMAL(5,2))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF pct >= 70 THEN RETURN 'Excellent';
    ELSEIF pct >= 50 THEN RETURN 'Good';
    ELSE RETURN 'Low';
    END IF;
END $$
DELIMITER ;

-- Q41. Use the function above.
SELECT LibraryName, CardCategory(PercentResidentsCard)
FROM libraries;

-- Q42. Create a stored procedure to get libraries by county.
DELIMITER $$
CREATE PROCEDURE GetLibrariesByCounty(IN countyName VARCHAR(50))
BEGIN
    SELECT * FROM libraries WHERE County = countyName;
END $$
DELIMITER ;

-- Q43. Call the procedure.
CALL GetLibrariesByCounty('Hartford');

-- Q44. Create a log table for trigger.
CREATE TABLE IF NOT EXISTS Library_Log (
    LogID INT AUTO_INCREMENT PRIMARY KEY,
    LibraryName VARCHAR(150),
    ActionType VARCHAR(20),
    ActionTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Q45. Create a trigger for insert logging.
DELIMITER $$
CREATE TRIGGER trg_after_library_insert
AFTER INSERT ON libraries
FOR EACH ROW
BEGIN
    INSERT INTO Library_Log (LibraryName, ActionType)
    VALUES (NEW.LibraryName, 'INSERT');
END $$
DELIMITER ;

-- Q46. Find library balance (income – expenditure).
SELECT LibraryName, 
OperatingIncome, OperatingExpenditure,
(OperatingIncome - OperatingExpenditure) AS Balance
FROM libraries ORDER BY Balance DESC;

-- Q47. Calculate internet users per 1000 population, avoid division by zero.
SELECT LibraryName,
       CASE WHEN PopulationServiceArea = 0 THEN NULL
            ELSE (InternetUse / PopulationServiceArea) * 1000
       END AS InternetUsersPer1000
FROM libraries;

-- Q48. Program efficiency score.
SELECT LibraryName,
(TotalAttendance / TotalPrograms) AS AvgAttendance
FROM libraries WHERE TotalPrograms > 0;

-- Q49. Top 5 libraries by circulation per capita.
SELECT LibraryName, CirculationPerCapita
FROM libraries ORDER BY CirculationPerCapita DESC LIMIT 5;

-- Q50. Library with highest reference questions per capita.
SELECT LibraryName, ReferencePerCapita
FROM libraries
WHERE ReferencePerCapita IS NOT NULL
ORDER BY ReferencePerCapita DESC
LIMIT 1;

