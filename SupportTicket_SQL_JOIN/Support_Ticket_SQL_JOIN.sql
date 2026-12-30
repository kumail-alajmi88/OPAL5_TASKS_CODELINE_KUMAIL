-- 1
SELECT t.ticket_number, c.category_name FROM ticket t
INNER JOIN ticket_category c ON t.category_id = c.category_id
ORDER BY t.ticket_number;

-- 2
SELECT t.ticket_number, u.email AS agent_email, a.responsibility FROM ticket t
INNER JOIN ticket_assignment a ON t.ticket_id = a.ticket_id
INNER JOIN app_user u ON a.agent_id = u.user_id
ORDER BY t.ticket_number, u.email;

-- 3
SELECT c.category_name, t.ticket_number FROM ticket_category c
LEFT JOIN ticket t ON c.category_id = t.category_id
ORDER BY c.category_name, t.ticket_number;

-- 4
SELECT c.category_id, c.category_name FROM ticket_category c
LEFT JOIN ticket t ON c.category_id = t.category_id WHERE t.ticket_id IS NULL
ORDER BY c.category_id;

-- 5
SELECT g.tag_name, t.ticket_number FROM ticket_tag tt
RIGHT JOIN tag g ON tt.tag_id = g.tag_id
LEFT JOIN ticket t ON tt.ticket_id = t.ticket_id
ORDER BY g.tag_name, t.ticket_number;

-- 6
SELECT c.category_name, t.ticket_number FROM ticket_category c
FULL OUTER JOIN ticket t ON c.category_id = t.category_id
ORDER BY c.category_name, t.ticket_number;

-- 7
SELECT g.tag_name, r.role_name FROM tag g
CROSS JOIN role r ORDER BY g.tag_name, r.role_name;

-- 8
SELECT child.category_name AS child_category, parent.category_name AS parent_category
FROM ticket_category child
INNER JOIN ticket_category parent ON child.parent_category_id = parent.category_id
ORDER BY parent.category_name, child.category_name;

-- 9
SELECT t.ticket_number, g.tag_name FROM ticket_tag tt
INNER JOIN ticket t ON tt.ticket_id = t.ticket_id
INNER JOIN tag g ON tt.tag_id = g.tag_id
ORDER BY t.ticket_number, g.tag_name;

-- 10
SELECT t.ticket_number, u.email AS customer_email, p.company_name, c.category_name
FROM ticket t
INNER JOIN app_user u ON t.requester_id = u.user_id
INNER JOIN customer_profile p ON u.user_id = p.user_id
INNER JOIN ticket_category c ON t.category_id = c.category_id
ORDER BY t.ticket_number;

-- 11
SELECT m.message_id, t.ticket_number, u.email AS author_email, f.file_name
FROM ticket_message m
INNER JOIN ticket t ON m.ticket_id = t.ticket_id
INNER JOIN app_user u ON m.author_id = u.user_id
LEFT JOIN ticket_attachment f ON m.message_id = f.message_id
ORDER BY m.message_id;

-- 12
SELECT t.ticket_number, m.message_body AS public_message
FROM ticket t
LEFT JOIN ticket_message m ON t.ticket_id = m.ticket_id AND m.is_internal = 0
ORDER BY t.ticket_number, m.message_id;
