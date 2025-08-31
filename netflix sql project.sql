create table netflix(
show_id VARCHAR(6),
type VARCHAR(10),
titile VARCHAR(150),
director VARCHAR(208),
casts VARCHAR(1000),
country VARCHAR(150),
date_added VARCHAR(50),
release_year INT,
rating VARCHAR(10),
duration VARCHAR(15),
listed_in VARCHAR(100),
description VARCHAR(250)
);
select * FROM netflix;
select DISTINCT type from netflix;
-- 15 business problems
-- 1. count the number of movies vs tv shows
SELECT type, COUNT(*) as total_content FROM netflix GROUP By type;
-- 2. find the most common rating for movies and tv shows
SELECT
    type,
    rating,
    total_count,
    RANK() OVER (PARTITION BY type ORDER BY total_count DESC) as ranking
FROM (
    SELECT
        type,
        rating,
        COUNT(*) as total_count
    FROM
        Netflix
    GROUP BY
        type,
        rating
) AS ranked_counts
ORDER BY
    type,
    ranking ASC;
-- 3. List all movies released in a specific year
SELECT * FROM netflix
WHERE 
type = 'Movie'
AND 
release_year = 2020;
-- 4. find top 5 countries with the most content on netflix
SELECT
UNNEST (STRING_TO_ARRAY(country, ',')) as new_country,
COUNT(show_id) as total_content
FROM netflix
GROUP BY 1
ORDER BY 2 DESC
LIMIT 5;
-- 5. identify the longest movie
SELECT * FROM netflix
WHERE
type ='Movie'
AND 
duration = (SELECT MAX (duration) FROM netflix);
-- 6. find content added in the last 5 years
SELECT * FROM netflix
WHERE TO_DATE(date_added, 'Month,DD,YYYY') >= CURRENT_DATE - INTERVAL '5 years';
-- 7. find all the movies/tv shows by director 'rajiv chilaka'
SELECT * FROM netflix
WHERE director LIKE '%Rajiv Chilaka%';
-- 8. List all tv shows with more than 5 seasons
SELECT *
FROM netflix
WHERE type = 'TV Show'
  AND CAST(SPLIT_PART(duration, ' ', 1) AS INTEGER) > 5;
-- 9. count the number of content items in each genre
SELECT 
UNNEST(STRING_TO_ARRAY(listed_in, ',')) as genre,
COUNT(show_id) as total_content
FROM netflix
GROUP BY 1;
-- 10. find each year and the average numbers of content release by india on netflix.return top 5 year with highest avg content release
SELECT 
EXTRACT (year FROM TO_DATE(date_added,'month,DD,YYYY')) as year,
COUNT(*) as yearly_content,
ROUND(
COUNT(*)::numeric/(SELECT COUNT(*) FROM netflix WHERE country = 'India')::numeric * 100
,2)as avg_content_per_year
FROM netflix
WHERE country = 'India'
GROUP BY 1;
-- 11. list all movies thar are documentries
SELECT * FROM netflix
WHERE 
listed_in ILIKE '%documentaries%';
-- 12. find all content without a director
SELECT * FROM netflix
WHERE
director IS NULL;
-- 13. find how many movies actor salman khan appered in last 10 years
SELECT * FROM netflix
WHERE
 casts ILIKE '%salman khan%'
 AND 
 release_year > EXTRACT(YEAR FROM CURRENT_DATE) - 10;
 -- 14. find the top 10 actors who have appeared in the highest number of movies produced in india
 SELECT 
 UNNEST(STRING_TO_ARRAY(casts, ',')) as actors,
 COUNT(*) as total_content
 FROM netflix
 WHERE country ILIKE '%india'
 GROUP BY 1
 ORDER BY 2 DESC
 LIMIT 10;
 -- 15. categorize the content based on the presence of the keyword 'kill' and 'violence' in the description field .
 -- label content containing these keywords as 'bad' and all other content as 'good' . count how many items fall into each category
 WITH new_table AS (
    SELECT 
        *,
        CASE 
            WHEN description ILIKE '%kill%' OR description ILIKE '%violence%' 
                THEN 'Bad content'
            ELSE 'Good content'
        END AS category
    FROM netflix
)
SELECT 
    category, 
    COUNT(*) AS total_content
FROM new_table
GROUP BY 1;