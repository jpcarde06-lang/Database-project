--Travel Points Database
--Phase 6 Queries


--Wallet
SELECT c.first_name || ' ' || c.last_name AS customer_name,
       COUNT(pb.program_id) AS programs_held,
       SUM(pb.points) AS total_points
FROM customer c
LEFT OUTER JOIN point_balance pb
  ON pb.customer_id = c.customer_id
 AND pb.balance_date = '01-NOV-2026'
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY programs_held DESC, c.customer_id;

--Cheapest Destinations
SELECT d.city,
       d.country,
       COUNT(*) AS award_options,
       COUNT(DISTINCT aa.program_id) AS programs,
       MIN(aa.points_cost) AS fewest_points,
       ROUND(AVG(aa.points_cost)) AS avg_points
FROM award_availability aa
JOIN destination d ON d.dest_id = aa.dest_id
GROUP BY d.city, d.country
ORDER BY fewest_points, d.city;

--Where can I travel?
SELECT 
       d.city,
       d.country,
       COUNT(*) AS bookable_seats,
       MIN(aa.points_cost) AS cheapest_points
FROM point_balance pb
JOIN transfer_partner tp ON tp.from_program_id = pb.program_id
JOIN award_availability aa ON aa.program_id = tp.to_program_id
JOIN destination d ON d.dest_id = aa.dest_id
WHERE pb.customer_id = 1001
  AND pb.balance_date = '01-NOV-2026'
  AND aa.points_cost <= pb.points * tp.transfer_ratio
GROUP BY d.city, d.country
ORDER BY cheapest_points;

--Cheapest way to book
SELECT o.airport_code || '-' || d.airport_code AS route,
       al.airline_name AS operated_by,
       lp.program_name AS book_through,
       aa.points_cost,
       aa.cash_fees,
       pb.points * tp.transfer_ratio AS points_available
FROM point_balance pb
JOIN transfer_partner tp ON tp.from_program_id = pb.program_id
JOIN award_availability aa ON aa.program_id = tp.to_program_id
JOIN loyalty_program lp ON lp.program_id = aa.program_id
JOIN airline al ON al.airline_id = aa.airline_id
JOIN destination o ON o.dest_id = aa.origin_id
JOIN destination d ON d.dest_id = aa.dest_id
WHERE pb.customer_id = 1001
  AND pb.balance_date = '01-NOV-2026'
  AND d.city = 'London'
  AND aa.cabin = 'BUSINESS'
  AND aa.points_cost <= pb.points * tp.transfer_ratio
ORDER BY aa.points_cost, aa.cash_fees;

--Which program earns the most points
SELECT lp.program_name,
       COUNT(*) AS rewards,
       SUM(r.points) AS total_earned
FROM reward r
JOIN loyalty_program lp ON lp.program_id = r.program_id
GROUP BY lp.program_name
HAVING SUM(r.points) > 10000
ORDER BY total_earned DESC;