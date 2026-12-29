-- 1
SELECT * FROM ticket;

-- 2
SELECT company_name AS company_name FROM customer_profile ORDER BY company_name ASC;

-- 3
SELECT ticket_number, status FROM ticket WHERE status = 'Open';

-- 4
SELECT ticket_number, channel FROM ticket WHERE channel = 'Email' OR channel = 'Chat';

-- 5
SELECT category_id,category_name FROM ticket_category WHERE parent_category_id IS NULL; 

-- 6
SELECT message_id, message_body, created_at FROM ticket_message 
WHERE ticket_id = 100 ORDER BY created_at ASC;

-- 7
SELECT message_id, message_body, is_internal FROM ticket_message 
WHERE is_internal = 1;

-- 8
SELECT category_name FROM ticket_category WHERE category_name LIKE 'L%';

-- 9
SELECT company_name FROM customer_profile WHERE company_name LIKE '%e%';

-- 10
SELECT attachment_id, file_name FROM ticket_attachment
WHERE file_name LIKE '%.png';

-- 11
SELECT TOP 2 ticket_number, subject FROM ticket 
ORDER BY ticket_number DESC;

-- 12
SELECT TOP 3 user_id, first_name FROM app_user
ORDER BY first_name ASC;