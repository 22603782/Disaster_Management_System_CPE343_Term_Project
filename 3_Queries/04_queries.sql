-- =====================================================================
--  CMPE343 Term Project - Disaster Management System (Türkiye)
--  File 4 of 4: QUERIES - 15 queries for management
--  Run after 03_dml_update_delete.sql
--  Supabase SQL Editor: highlight ONE query and press Run.
-- =====================================================================


-- Q1. The 10 disasters with the most deaths                     (ORDER BY)
SELECT disaster_name, start_date, deaths
FROM disaster
WHERE deaths IS NOT NULL
ORDER BY deaths DESC
LIMIT 10;


-- Q2. Number of victims in each condition                (COUNT, GROUP BY)
SELECT condition_status, COUNT(*)
FROM victim
GROUP BY condition_status
ORDER BY COUNT(*) DESC;


-- Q3. Total money given by each type of donor              (SUM, GROUP BY)
SELECT donor_type, SUM(amount)
FROM donation
GROUP BY donor_type
ORDER BY SUM(amount) DESC;


-- Q4. Average capacity of each type of shelter         (AVG, ROUND, GROUP BY)
SELECT shelter_type, ROUND(AVG(capacity))
FROM shelter
GROUP BY shelter_type
ORDER BY ROUND(AVG(capacity)) DESC;


-- Q5. Provinces with 4 or more disasters                (JOIN, GROUP BY, HAVING)
SELECT region.region_name, COUNT(*)
FROM disaster
JOIN region ON disaster.region_id = region.region_id
GROUP BY region.region_name
HAVING COUNT(*) >= 4
ORDER BY COUNT(*) DESC;


-- Q6. Disasters since 2023 with their type name                    (INNER JOIN)
SELECT disaster.disaster_name, disaster_type.type_name, disaster.start_date
FROM disaster
JOIN disaster_type ON disaster.type_id = disaster_type.type_id
WHERE disaster.start_date >= '2023-01-01'
ORDER BY disaster.start_date;


-- Q7. Disasters since 2023 and their shelters.
--     Disasters with no shelter are also shown (shelter_name is NULL)
--                                                         (LEFT OUTER JOIN)
SELECT disaster.disaster_name, shelter.shelter_name
FROM disaster
LEFT JOIN shelter ON disaster.disaster_id = shelter.disaster_id
WHERE disaster.start_date >= '2023-01-01'
ORDER BY disaster.disaster_name;


-- Q8. Provinces where no disaster was recorded      (LEFT OUTER JOIN + IS NULL)
SELECT region.region_name, region.geographic_region
FROM region
LEFT JOIN disaster ON region.region_id = disaster.region_id
WHERE disaster.disaster_id IS NULL
ORDER BY region.region_name;


-- Q9. The 10 biggest donations above the average donation        (SUBQUERY)
SELECT donor_name, donor_type, amount
FROM donation
WHERE amount > (SELECT AVG(amount) FROM donation)
ORDER BY amount DESC
LIMIT 10;


-- Q10. Rescue teams that worked on the Kahramanmaraş Earthquakes 2023
--      (disaster_id 90)                                     (SUBQUERY with IN)
SELECT team_name, specialization
FROM rescue_team
WHERE team_id IN (SELECT team_id FROM team_assignment WHERE disaster_id = 90)
ORDER BY team_name;


-- Q11. Victims' names written in different ways            (STRING FUNCTIONS)
SELECT first_name, last_name,
       CONCAT(first_name, ' ', last_name) AS full_name,
       UPPER(last_name)                   AS last_name_upper,
       LENGTH(first_name)                 AS first_name_length
FROM victim
ORDER BY victim_id
LIMIT 10;


-- Q12. The 10 oldest registered victims and their age         (DATE FUNCTIONS)
SELECT first_name, last_name, birth_date,
       EXTRACT(YEAR FROM AGE(birth_date)) AS age
FROM victim
WHERE birth_date IS NOT NULL
ORDER BY birth_date
LIMIT 10;


-- Q13. The 10 biggest provinces, population in millions  (NUMERIC FUNCTIONS)
SELECT region_name, population,
       ROUND(population / 1000000.0, 2) AS population_millions
FROM region
ORDER BY population DESC
LIMIT 10;


-- Q14. The 10 disasters that received the most donations   (JOIN, SUM, GROUP BY)
SELECT disaster.disaster_name, SUM(donation.amount)
FROM donation
JOIN disaster ON donation.disaster_id = disaster.disaster_id
GROUP BY disaster.disaster_name
ORDER BY SUM(donation.amount) DESC
LIMIT 10;


-- Q15. The 10 rescue teams deployed most often          (JOIN, COUNT, GROUP BY)
SELECT rescue_team.team_name, COUNT(*)
FROM team_assignment
JOIN rescue_team ON team_assignment.team_id = rescue_team.team_id
GROUP BY rescue_team.team_name
ORDER BY COUNT(*) DESC
LIMIT 10;
