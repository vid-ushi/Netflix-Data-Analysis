-- Q1
-- Using the Viewing History table, identify the top 3 most-watched movies based on 
-- viewing hours.
SELECT
       c.TitleName AS Movie_Name, 
       SUM(v.Runtime) AS Total_Hours
FROM ViewingHistory v
JOIN Content c ON v.ContentID = c.ContentID
GROUP BY c.TitleName
ORDER BY Total_Hours DESC
LIMIT 3;

-- Q2
-- Partition the viewing hours by category and genre to find the top genre in each 
-- category. Use the rank function to rank genres within each category. 

SELECT *
FROM (
    SELECT 
        c.Category,
        c.Genre,
        SUM(v.Runtime) AS Total_Hours,
        RANK() OVER (PARTITION BY c.Category ORDER BY SUM(v.Runtime) DESC) AS Genre_Rank
    FROM ViewingHistory v
    JOIN Content c ON v.ContentID = c.ContentID
    GROUP BY c.Category, c.Genre
) ranked
WHERE Genre_Rank = 1
ORDER BY Category;


-- Q3
-- Determine the number of subscriptions for each plan. Display Plan ID, Plan Name and 
-- Subscriber count in descending order of Subscriber count. 
SELECT
        p.PlanID, 
        p.PlanName,
        COUNT(s.CustID) AS SUBSCRIBER
FROM plans p
JOIN Subscribes s ON p.PlanID = s.PlanID
GROUP BY p.PlanID,  p.PlanName
ORDER BY SUBSCRIBER DESC;

-- Q4
-- Which device type is most commonly used to access Netflix content? Provide the Device 
-- Type and count of accesses. 
SELECT
        d.DeviceType,
        COUNT(u.DeviceID) AS Access_count
FROM uses u
JOIN Devices d ON d.DeviceID = u.DeviceID
GROUP BY d.DeviceType
ORDER BY Access_count DESC
LIMIT 1;

-- Q5
-- Compare the viewing trends of movies versus TV shows. What is the average viewing
-- time for movies and TV shows separately?
SELECT 
	    c.Category,
        AVG(v.Runtime) AS AVG_VIEWING_TIME
FROM viewinghistory v
JOIN content c ON c.ContentID = v.ContentID
GROUP BY c.Category
ORDER BY AVG_VIEWING_TIME;

-- Q6
-- Identify the most preferred language by customers. Provide the number of customers,
-- and language.
SELECT
		Language,
        COUNT( DISTINCT CustID) AS Num_Customer
FROM customerslanguagepreferred
GROUP BY Language
ORDER BY Num_Customer DESC
LIMIT 1; 


-- Q7
-- How many customers have adult accounts versus child accounts?
--  Provide the count for each type.
SELECT 'ADULT ACCOUNT' AS AccountType, COUNT(*) AS Total
FROM adultacc 
UNION ALL
SELECT 'CHILD ACCOUNT' AS ACCOUNTTYPE, COUNT(*) AS Total
FROM childacc;

-- Q8
-- Determine the average number of profiles created per customer account
SELECT 
    ROUND(AVG(ProfileCount),2) AS AvgProfilesPerCustomer
FROM (
    SELECT C.CustID, COUNT(P.ProfileID) AS ProfileCount
    FROM Customers C
    LEFT JOIN Profiles P ON C.CustID = P.CustID
    GROUP BY C.CustID
) AS ProfileCounts;

-- Q9
-- Identify the content that has the lowest average viewing time per user. Provide the titles 
-- and their average viewing time. 

SELECT 
    C.TitleName,
    ROUND(AVG(V.Runtime),2) AS AvgViewingTime
FROM ViewingHistory V
JOIN Content C ON V.ContentID = C.ContentID
GROUP BY C.ContentID, C.TitleName
ORDER BY AvgViewingTime ASC
LIMIT 1;

-- Q10
-- Determine the count for each content type. 
SELECT 
    Category AS ContentType, 
    COUNT(*) AS ContentCount
FROM Content
GROUP BY ContentType;

-- Q11
--  Compare the number of customers that have unlimited access and who do not. 

SELECT 
    P.ContentAccess,
    COUNT(DISTINCT S.CustID) AS CustomerCount
FROM Subscribes S
JOIN Plans P ON S.PlanID = P.PlanID
GROUP BY P.ContentAccess;

-- Q12
-- Find Average monthly price for plans with Content Access as "unlimited".

SELECT 
    AVG(p.MonthlyPrice) AS AvgMonthlyPrice
FROM plans p
WHERE p.ContentAccess = 'unlimited';


-- Q13
-- List all the customers who have taken the plan for till 2028 and later. Display
-- CustomerID, Customer name and Expiration Date of the plan, ordered by Expiration
-- Date in descending order first, and then by Customer Name

SELECT 
	c.CUSTID AS CustomerID,
    CONCAT(c.FNAME,' ',c.LNAME) AS CustomerName,
    pm.ExpirationDate
FROM customers c
JOIN paymentmethod pm ON c.CUSTID = pm.CUSTID
WHERE YEAR(ExpirationDate) >=2028
ORDER BY  pm.ExpirationDate DESC, CustomerID ASC;

-- Q14
-- . Display Average Revenue generated from each city. Rank city based on average
-- customerslanguagepreferredrevenue

SELECT 
    pm.City,
    AVG(CAST(ph.PaymentAmount AS DECIMAL(10,2))) AS AvgRevenue,
    RANK() OVER (ORDER BY AVG(CAST(ph.PaymentAmount AS DECIMAL(10,2))) DESC) AS RankNo
FROM PaymentHistory ph
JOIN PaymentMethod pm ON ph.CardID = pm.CardID
GROUP BY pm.City
ORDER BY AvgRevenue DESC;

-- Q15
--  Display most frequently viewed genre among adults for each categ

SELECT Category, Genre, ViewCount
FROM (
    SELECT 
        c.Category,
        c.Genre,
        COUNT(*) AS ViewCount,
        RANK() OVER (PARTITION BY c.Category ORDER BY COUNT(*) DESC) AS rnk
    FROM ViewingHistory vh
    JOIN Content c ON vh.ContentID = c.ContentID
    JOIN AdultAcc a ON vh.ProfileID = a.ProfileID
    GROUP BY c.Category, c.Genre
) ranked
WHERE rnk = 1;

