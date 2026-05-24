# Project Overview

-- This project analyzes consumer preferences and restaurant ratings using MySQL Workbench to generate meaningful business insights from relational data.

# **Consumers Table** → Stores demographic and lifestyle information about consumers such as age, occupation, budget, and food preferences.

# **Restaurants Table** → Contains restaurant details including name, city, pricing, parking, and available services.

# **Ratings Table** → Stores ratings given by consumers to restaurants for overall experience, food, and service.

# **Restaurant_Cuisines Table** → Maintains information about the different cuisines served by each restaurant.

# **Consumer_Preferences Table** → Stores the preferred cuisine choices of consumers.


CREATE DATABASE RESTAURANTDB;
USE RESTAURANTDB;

CREATE TABLE consumer_preferences(
Consumer_ID int primary key,
Preferred_Cuisine varchar(56)
);

select * from consumer_preferences;
select * from ratings;
select * from consumers;
select * from restaurant_cuisines;
select * from  restaurants;

-- Using the WHERE clause to filter data based on specific criteria.

-- 1. details of consumers who live in the city of 'Cuernavaca'
select * from consumers
where city="Cuernavaca";

-- 2. Consumers who are Students AND Smokers
select ï»¿Consumer_ID, Age, Occupation from consumers
where Occupation="Students" AND Smoker="Yes";

-- 3. Restaurants serving Wine & Beer with Medium price
SELECT Name, City, Alcohol_Service, Price
FROM restaurants
WHERE Alcohol_Service = 'Wine & Beer'
AND Price = 'Medium';

-- 4. Restaurants that are part of a Franchise
SELECT Name, City
FROM restaurants
WHERE Franchise = 'Yes';

-- 5. Ratings where Overall Rating = Highly Satisfactory (value = 2)
SELECT ï»¿Consumer_ID, Restaurant_ID, Overall_Rating
FROM ratings
WHERE Overall_Rating = 2;

-- Questions JOINs with Subqueries

-- 1. Restaurants with Overall_Rating = 2
SELECT DISTINCT r.Name, r.City
FROM restaurants r
JOIN ratings rt
ON r.ï»¿Restaurant_ID = rt.Restaurant_ID
WHERE rt.Overall_Rating = 2;

-- 2. Consumers who rated restaurants in San Luis Potosi
SELECT DISTINCT c.ï»¿Consumer_ID, c.Age
FROM consumers c
JOIN ratings rt
ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
JOIN restaurants r
ON rt.Restaurant_ID = r.ï»¿Restaurant_ID
WHERE r.City = 'San Luis Potosi';

-- 3. Mexican cuisine restaurants rated by consumer U1001
SELECT DISTINCT r.Name
FROM restaurants r
JOIN restaurant_cuisines rc
ON r.ï»¿Restaurant_ID = rc.ï»¿Restaurant_ID
JOIN ratings rt
ON r.ï»¿Restaurant_ID = rt.Restaurant_ID
WHERE rc.Cuisine = 'Mexican'
AND rt.ï»¿Consumer_ID = 'U1001';

-- 4. Consumers preferring American cuisine with Medium budget
SELECT *
FROM consumers
WHERE Country = 'American'
AND Budget = 'Medium';

-- 5. Restaurants with Food_Rating below average
SELECT DISTINCT r.Name, r.City
FROM restaurants r
JOIN ratings rt
ON r.ï»¿Restaurant_ID = rt.Restaurant_ID
WHERE rt.Food_Rating < (
    SELECT AVG(Food_Rating)
    FROM ratings
);

-- 6. Consumers who rated restaurants but never rated Italian cuisine restaurants
SELECT DISTINCT c.ï»¿Consumer_ID, c.Age, c.Occupation
FROM consumers c
JOIN ratings rt
ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
WHERE c.ï»¿Consumer_ID NOT IN (
    SELECT rt.ï»¿Consumer_ID
    FROM ratings rt
    JOIN Restaurant_Cuisines rc
    ON rt.Restaurant_ID = rc.ï»¿Restaurant_ID
    WHERE rc.Cuisine = 'Italian'
);

-- 7. Restaurants rated by consumers older than 30
SELECT DISTINCT r.Name
FROM restaurants r
JOIN ratings rt
ON r.ï»¿Restaurant_ID = rt.Restaurant_ID
JOIN consumers c
ON rt.ï»¿Consumer_ID = c.ï»¿Consumer_ID
WHERE c.Age > 30;

-- 8. Mexican cuisine lovers who gave Overall_Rating = 0
SELECT DISTINCT c.ï»¿Consumer_ID, c.Occupation
FROM consumers c
JOIN ratings rt
ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
WHERE c.Country = 'Mexican'
AND rt.Overall_Rating = 0;

-- 9. Pizzeria restaurants in cities where at least one Student lives
SELECT DISTINCT r.Name, r.City
FROM restaurants r
JOIN Restaurant_Cuisines rc
ON r.ï»¿Restaurant_ID = rc.ï»¿Restaurant_ID
WHERE rc.Cuisine = 'Pizzeria'
AND r.City IN (
    SELECT DISTINCT City
    FROM consumers
    WHERE Occupation = 'Student'
);

-- 10. Social Drinkers who rated restaurants with No parking
SELECT DISTINCT c.ï»¿Consumer_ID, c.Age
FROM consumers c
JOIN ratings rt
ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
JOIN restaurants r
ON rt.Restaurant_ID = r.ï»¿Restaurant_ID
WHERE c.Drink_Level = 'Social Drinker'
AND r.Parking = 'No';

-- Questions Emphasizing WHERE Clause and Order of Execution

-- 1. Students who rated more than 2 restaurants
SELECT c.ï»¿Consumer_ID,
       COUNT(rt.Restaurant_ID) AS Total_Restaurants_Rated
FROM consumers c
JOIN ratings rt
ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
WHERE c.Occupation = 'Student'
GROUP BY c.ï»¿Consumer_ID
HAVING COUNT(rt.Restaurant_ID) > 2;

-- 2. Consumers with Engagement_Score = 2 using Public transportation
SELECT ï»¿Consumer_ID, Age, FLOOR(Age / 10) AS Engagement_Score
FROM consumers
WHERE FLOOR(Age / 10) = 2
AND Transportation_Method = 'Public';

-- 3. Cuernavaca restaurants with average Overall_Rating > 1.0
SELECT r.Name, r.City,
AVG(rt.Overall_Rating) AS Average_Overall_Rating
FROM restaurants r
JOIN ratings rt
ON r.ï»¿Restaurant_ID = rt.Restaurant_ID
WHERE r.City = 'Cuernavaca'
GROUP BY r.ï»¿Restaurant_ID, r.Name, r.City
HAVING AVG(rt.Overall_Rating) > 1.0;

-- 4. Married consumers whose Food_Rating = Service_Rating with Overall_Rating = 2
SELECT DISTINCT c.ï»¿Consumer_ID, c.Age
FROM consumers c
JOIN ratings rt ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
WHERE c.Marital_Status = 'Married'
AND rt.Food_Rating = rt.Service_Rating
AND rt.Overall_Rating = 2;

-- 5. Employed consumers who gave Food_Rating = 0 to restaurants in Ciudad Victoria
SELECT DISTINCT c.ï»¿Consumer_ID, c.Age, r.Name
FROM consumers c
JOIN ratings rt
ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
JOIN restaurants r
ON rt.Restaurant_ID = r.ï»¿Restaurant_ID
WHERE c.Occupation = 'Employed'
AND rt.Food_Rating = 0
AND r.City = 'Ciudad Victoria';

-- Advanced SQL Concepts: Derived Tables, CTEs, Window Functions, Views, Stored Procedures

-- 1. CTE — Consumers from San Luis Potosi who rated Mexican restaurants with Overall_Rating = 2
WITH SLP_Consumers AS (
    SELECT ï»¿Consumer_ID, Age
    FROM consumers
    WHERE City = 'San Luis Potosi'
)

SELECT sc.ï»¿Consumer_ID,
       sc.Age,
       r.Name AS Restaurant_Name
FROM SLP_Consumers sc
JOIN Ratings rt
ON sc.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
JOIN restaurants r
ON rt.Restaurant_ID = r.ï»¿Restaurant_ID
JOIN Restaurant_Cuisines rc
ON r.ï»¿Restaurant_ID = rc.ï»¿Restaurant_ID
WHERE rc.Cuisine = 'Mexican'
AND rt.Overall_Rating = 2;

-- 2. Average age by Occupation (only consumers who rated at least once)
SELECT Occupation, AVG(Age) AS Average_Age
FROM (
SELECT DISTINCT c.ï»¿Consumer_ID, c.Age, c.Occupation
FROM consumers c
JOIN ratings rt
ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
) RatedConsumers
GROUP BY Occupation;

-- 3. CTE + Ranking ratings in Cuernavaca restaurants
WITH CuernavacaRatings AS (
    SELECT rt.Restaurant_ID, rt.ï»¿Consumer_ID, rt.Overall_Rating
	FROM ratings rt
    JOIN restaurants r
    ON rt.Restaurant_ID = r.ï»¿Restaurant_ID
    WHERE r.City = 'Cuernavaca'
)

SELECT Restaurant_ID, ï»¿Consumer_ID, Overall_Rating, RANK() OVER (
           PARTITION BY Restaurant_ID
           ORDER BY Overall_Rating DESC
       ) AS RatingRank
FROM CuernavacaRatings;

-- 4. Show each rating with consumer's average Overall_Rating
SELECT rt.ï»¿Consumer_ID, rt.Restaurant_ID, rt.Overall_Rating, AVG(rt.Overall_Rating)
OVER (PARTITION BY rt.ï»¿Consumer_ID) AS Consumer_Average_Rating
FROM ratings rt;

-- 5. CTE — Low budget students and top 3 preferred cuisines
WITH LowBudgetStudents AS (
    SELECT ï»¿Consumer_ID
    FROM consumers
    WHERE Occupation = 'Student'
    AND Budget = 'Low'
),

RankedCuisines AS (
    SELECT cp.ï»¿Consumer_ID,
           cp.Preferred_Cuisine,
           ROW_NUMBER() OVER (
               PARTITION BY cp.ï»¿Consumer_ID
               ORDER BY cp.Preferred_Cuisine
           ) AS rn
    FROM Consumer_Preferences cp
    JOIN LowBudgetStudents lbs
    ON cp.ï»¿Consumer_ID = lbs.ï»¿Consumer_ID
)

SELECT ï»¿Consumer_ID,
       Preferred_Cuisine
FROM RankedCuisines
WHERE rn <= 3;

-- 6. LEAD() function for Consumer U1008
SELECT Restaurant_ID, Overall_Rating, LEAD(Overall_Rating)
OVER (ORDER BY Restaurant_ID) AS Next_Rating
FROM (
    SELECT Restaurant_ID, Overall_Rating
    FROM Ratings
    WHERE ï»¿Consumer_ID = 'U1008'
) ConsumerRatings;

-- 7. Create VIEW — HighlyRatedMexicanRestaurants
CREATE VIEW HighlyRatedMexicanRestaurants AS
SELECT r.ï»¿Restaurant_ID, r.Name, r.City
FROM Restaurants r
JOIN Restaurant_Cuisines rc
ON r.ï»¿Restaurant_ID = rc.ï»¿Restaurant_ID
JOIN Ratings rt
ON r.ï»¿Restaurant_ID = rt.Restaurant_ID
WHERE rc.Cuisine = 'Mexican'
GROUP BY r.ï»¿Restaurant_ID, r.Name, r.City
HAVING AVG(rt.Overall_Rating) > 1.5;

-- 8. Mexican cuisine lovers who never rated HighlyRatedMexicanRestaurants
WITH MexicanConsumers AS (
    SELECT ï»¿Consumer_ID
    FROM Consumers
    WHERE country = 'Mexican'
)

SELECT mc.ï»¿Consumer_ID
FROM MexicanConsumers mc
WHERE mc.ï»¿Consumer_ID NOT IN (
    SELECT DISTINCT rt.ï»¿Consumer_ID
    FROM Ratings rt
    JOIN HighlyRatedMexicanRestaurants hmr
    ON rt.Restaurant_ID = hmr.ï»¿Restaurant_ID
);

-- 9. Stored Procedure — GetRestaurantRatingsAboveThreshold
DELIMITER //

CREATE PROCEDURE GetRestaurantRatingsAboveThreshold (
    IN p_ï»¿Restaurant_ID VARCHAR(20),
    IN p_Min_Rating INT
)

BEGIN

    SELECT Consumer_ID, Overall_Rating, Food_Rating, Service_Rating
    FROM Ratings
    WHERE Restaurant_ID = p_Restaurant_ID
    AND Overall_Rating >= p_Min_Rating;

END //

DELIMITER ;

-- 10. Top 2 highest-rated restaurants for each cuisine
WITH RestaurantRatings AS (

    SELECT rc.Cuisine,
           r.Name AS Restaurant_Name,
           r.City,
           AVG(rt.Overall_Rating) AS Avg_Rating

    FROM Restaurants r
    JOIN Restaurant_Cuisines rc
    ON r.ï»¿Restaurant_ID = rc.ï»¿Restaurant_ID
    JOIN Ratings rt
    ON r.ï»¿Restaurant_ID = rt.Restaurant_ID

    GROUP BY rc.Cuisine, r.ï»¿Restaurant_ID, r.Name, r.City
),

RankedRestaurants AS (

    SELECT *, DENSE_RANK() OVER (
       PARTITION BY Cuisine ORDER BY Avg_Rating DESC
           ) AS RankNum
    FROM RestaurantRatings
)

SELECT Cuisine, Restaurant_Name, City, Avg_Rating AS Overall_Rating
FROM RankedRestaurants
WHERE RankNum <= 2;

-- 11. VIEW + CTE — Top 5 consumers by average rating

-- Step 1 — Create View
CREATE VIEW ConsumerAverageRatings AS

SELECT ï»¿Consumer_ID, AVG(Overall_Rating) AS Average_Rating
FROM Ratings
GROUP BY ï»¿Consumer_ID;

-- Step 2 — Query Top 5 Consumers
WITH TopConsumers AS (
    SELECT ï»¿Consumer_ID, Average_Rating
    FROM ConsumerAverageRatings
    ORDER BY Average_Rating DESC
    LIMIT 5
)

SELECT tc.ï»¿Consumer_ID, tc.Average_Rating,
COUNT(DISTINCT rt.Restaurant_ID) AS Mexican_Restaurants_Rated
FROM TopConsumers tc
LEFT JOIN Ratings rt
ON tc.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
LEFT JOIN Restaurant_Cuisines rc
ON rt.Restaurant_ID = rc.ï»¿Restaurant_ID
WHERE rc.Cuisine = 'Mexican'
GROUP BY tc.ï»¿Consumer_ID, tc.Average_Rating;

-- 12. Stored Procedure: GetConsumerSegmentAndRestaurantPerformance

DELIMITER //
CREATE PROCEDURE GetConsumerSegmentAndRestaurantPerformance (
    IN p_ï»¿Consumer_ID VARCHAR(20)
)
BEGIN
SELECT c.ï»¿Consumer_ID,
CASE
   WHEN c.Budget = 'Low'
   THEN 'Budget Conscious'
   WHEN c.Budget = 'Medium'
   THEN 'Moderate Spender'
   WHEN c.Budget = 'High'
   THEN 'Premium Spender'
   ELSE 'Unknown Budget'
END AS Spending_Segment, r.Name AS Restaurant_Name, rt.Overall_Rating AS Consumer_Overall_Rating,
	AVG(rt2.Overall_Rating)
    OVER (PARTITION BY r.ï»¿Restaurant_ID)
    AS Restaurant_Average_Rating,
    CASE
    WHEN rt.Overall_Rating > AVG(rt2.Overall_Rating)
    OVER (PARTITION BY r.ï»¿Restaurant_ID)
	THEN 'Above Average'
    WHEN rt.Overall_Rating = AVG(rt2.Overall_Rating)
    OVER (PARTITION BY r.ï»¿Restaurant_ID)
    THEN 'At Average'
    ELSE 'Below Average'
    END AS Performance_Flag,
    RANK() OVER (
    PARTITION BY c.ï»¿Consumer_ID
    ORDER BY rt.Overall_Rating DESC
    ) AS Rating_Rank
    FROM Consumers c
    JOIN Ratings rt
    ON c.ï»¿Consumer_ID = rt.ï»¿Consumer_ID
    JOIN Restaurants r
    ON rt.Restaurant_ID = r.ï»¿Restaurant_ID
    JOIN Ratings rt2
    ON r.ï»¿Restaurant_ID = rt2.Restaurant_ID
    WHERE c.ï»¿Consumer_ID = p_ï»¿Consumer_ID;
END //

DELIMITER ;

-- 