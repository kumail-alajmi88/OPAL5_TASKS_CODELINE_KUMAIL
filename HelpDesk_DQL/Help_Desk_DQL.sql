
-- 1
SELECT * FROM ticket;

-- 2
SELECT ticket_number AS ticket_no FROM ticket ORDER BY ticket_number ASC;

-- 3
SELECT ticket_number, status FROM ticket WHERE status = 'Open';

-- 4
SELECT ticket_number, status, priority FROM ticket
WHERE status = 'Open' AND (priority = 'High' OR priority = 'Critical');

-- 5
SELECT ticket_number, asset_id FROM ticket WHERE asset_id IS NULL;

-- 6 
SELECT ticket_number FROM ticket WHERE ticket_number LIKE 'INC%';

-- 7
SELECT asset_tag, asset_type FROM asset WHERE asset_tag LIKE '%02';

-- 8 
SELECT user_id, first_name FROM App_user WHERE first_name LIKE '%a%';

-- 9
SELECT asset_tag, status, assigned_to FROM asset
WHERE status = 'Active' AND assigned_to IS NULL;

-- 10
SELECT sla_id, target_response_min, target_resolution_min FROM ticket_sla
WHERE breached =1;

-- 11
SELECT TOP 2 ticket_id, ticket_number FROM ticket ORDER BY ticket_id DESC;

-- 12 
SELECT TOP 1 sla_id, ticket_id, target_response_min FROM ticket_sla
WHERE target_response_min IS NOT NULL ORDER BY target_response_min ASC;