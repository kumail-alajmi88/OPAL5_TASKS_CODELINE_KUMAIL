-- 1
SELECT COUNT(*) AS ticket_count FROM ticket;

-- 2
SELECT COUNT(*) AS open_ticket_count FROM ticket WHERE status = 'Open';

-- 3
SELECT COUNT(DISTINCT requester_id) AS requester_count FROM ticket;

-- 4
SELECT category_id, COUNT(*) AS ticket_count FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id;

-- 5
SELECT MIN(tag_id) AS min_tag_id, MAX(tag_id) AS max_tag_id
FROM ticket_tag;

-- 6
SELECT ticket_id, COUNT(*) AS tag_count FROM ticket_tag
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY ticket_id;

-- 7
SELECT category_id, COUNT(*) AS ticket_count FROM ticket
WHERE status = 'Open'
GROUP BY category_id
ORDER BY category_id;

-- 8
SELECT category_id, COUNT(*) AS ticket_count FROM ticket
GROUP BY category_id
HAVING COUNT(*) > 1
ORDER BY category_id;

-- 9
SELECT category_id, COUNT(*) AS ticket_count FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id;

-- 10
SELECT c.category_id, COUNT(t.ticket_id) AS open_count
FROM ticket_category c
LEFT JOIN ticket t ON c.category_id = t.category_id
WHERE t.status = 'Open'
GROUP BY c.category_id
ORDER BY c.category_id;

-- 11
SELECT TOP 2 category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id;

-- 12
SELECT c.category_id, COUNT(*) AS ticket_count
FROM ticket_category c
JOIN ticket t ON t.category_id = c.category_id
GROUP BY c.category_id
HAVING COUNT(*) > 1
ORDER BY c.category_id;
