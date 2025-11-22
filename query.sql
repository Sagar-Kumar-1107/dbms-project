-- GROUP 16
-- Krish Agarwal - MA24Btech11014
-- Sagar Kumar - MA24Btech11020


-- Solution 1-

WITH report_counts AS (
    SELECT reports_to, COUNT(*) AS work_under
    FROM employee
    WHERE reports_to IS NOT NULL
    GROUP BY reports_to
)
SELECT e.employee_id, e.first_name, e.last_name, r.work_under
FROM employee e
JOIN report_counts r
ON e.employee_id = r.reports_to
WHERE r.work_under = (
    SELECT MAX(work_under) FROM report_counts
);

-- Solution 2-

with 
customer_purchases as (select cus.customer_id, cus.first_name, cus.last_name, count(invoice_line.track_id) as track_count from customer as cus natural join invoice natural join invoice_line group by customer_id),
max_tracks as (select max(track_count) as max_track from customer_purchases)
select *
from customer_purchases 
where track_count = (select max_track from max_tracks);

-- Solution 3-

with 
country_averages as (select billing_country as country, avg(total) as avg_invoice_total from invoice group by billing_country),
highest_averages as (select max(avg_invoice_total) as highest from country_averages)
select country, avg_invoice_total from country_averages where avg_invoice_total = (select highest from highest_averages);

-- solution 4-

with 
genre_track (track_id, track_genre) as (  select track_id, genre.name from track, genre where track.genre_id = genre.genre_id )
select track_genre, count(*) as records_sold, sum(unit_price) as revenue from genre_track natural join invoice_line group by track_genre order by revenue desc;



-- Solution 5 - 
with 
genre_track (track_id, track_genre) as (  select track_id, genre.name from track, genre where track.genre_id = genre.genre_id ),
count_table (track_genre, no_of_tracks) as (select track_genre, count(*) from genre_track group by track_genre)
select track_genre, no_of_tracks
from count_table
where no_of_tracks = (select max(no_of_tracks) from count_table);

-- Solution 6 -

with 
genre_track (track_id, track_genre) as (  select track_id, genre.name from track, genre where track.genre_id = genre.genre_id) 
select track_genre, count (*) as track_count from invoice natural join invoice_line natural join genre_track where billing_country = 'USA' group by track_genre order by count(*) desc limit 3;


-- Solution 7-
with
genre_track (track_id, track_genre) as (  select track_id, genre.name from track, genre where track.genre_id = genre.genre_id ),
tracks_sold (track_genre, records_sold) as ( select track_genre, count(*) from genre_track natural join invoice_line group by track_genre),
most_popular(pop_genre) as (select track_genre from tracks_sold where records_sold = (select max(records_sold) from tracks_sold)),
bought_popular (customer_id) as (select distinct customer_id from invoice natural join invoice_line natural join genre_track where track_genre = (select track_genre from most_popular) order by customer_id)
select count(*)
from customer
where (customer_id) not in (select customer_id from bought_popular);

-- Solution 8-

WITH new_table AS (
    SELECT track_id, COUNT(*) counting 
     FROM playlist_track
     GROUP BY track_id
)
SELECT COUNT(track_id)
 FROM new_table
 WHERE counting > 5;


-- Solution 9 -

SELECT COUNT(*) AS num_tracks
FROM (
  SELECT pt.track_id, COUNT(il.invoice_line_id) AS purchases
  FROM (SELECT DISTINCT track_id FROM playlist_track) pt
  LEFT JOIN invoice_line il ON pt.track_id = il.track_id
  GROUP BY pt.track_id
  HAVING COUNT(il.invoice_line_id) < 5
) sub;

-- Solution 10 -

SELECT COUNT(*) AS customers
FROM (
    SELECT c.customer_id
    FROM customer c
    JOIN invoice i ON c.customer_id = i.customer_id
    JOIN invoice_line il ON i.invoice_id = il.invoice_id
    JOIN track t ON il.track_id = t.track_id
    JOIN genre g ON t.genre_id = g.genre_id
    GROUP BY c.customer_id
    HAVING COUNT(DISTINCT g.genre_id) = (SELECT COUNT(*) FROM genre)
) AS sub;


