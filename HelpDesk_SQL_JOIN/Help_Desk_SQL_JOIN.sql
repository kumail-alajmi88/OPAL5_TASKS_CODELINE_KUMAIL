-- 1.
SELECT t.ticket_number, tm.team_name FROM ticket t
INNER JOIN team tm ON t.team_id = tm.team_id ORDER BY t.ticket_number;

-- 2
SELECT t.ticket_number, tm.team_name, d.department_name FROM ticket t
INNER JOIN team tm ON t.team_id = tm.team_id
INNER JOIN department d ON tm.department_id = d.department_id
ORDER BY t.ticket_number;

-- 3
SELECT tm.team_name, t.ticket_number FROM team tm
LEFT JOIN ticket t ON tm.team_id = t.team_id ORDER BY tm.team_name, t.ticket_number;


-- 4
SELECT tm.team_id, tm.team_name FROM team tm 
LEFT JOIN  ticket t ON tm.team_id = t.team_id WHERE t.ticket_id IS NULL
ORDER BY tm.team_id;

-- 5 
SELECT u.email AS user_email, ta.ticket_id FROM ticket_assignment ta 
RIGHT JOIN app_user u ON ta.technician_id = u.user_id
ORDER BY u.email, ta.ticket_id;

-- 6
SELECT tm.team_name, t.ticket_number FROM team tm
FULL OUTER JOIN ticket t ON tm.team_id = t.team_id ORDER BY tm.team_name, t.ticket_number;

-- 7
SELECT tm.team_name, r.role_name FROM team tm
CROSS JOIN role r ORDER BY tm.team_name, r.role_name;

-- 8
SELECT u1.first_name AS user_1, u2.first_name AS user_2, u1.role_id FROM app_user u1
INNER JOIN app_user u2 ON u1.role_id = u2.role_id AND u1.user_id < u2.user_id
ORDER BY u1.user_id, u2.user_id;

-- 9
SELECT tm.team_name, u.email AS member_email, m.team_role FROM team_member m
INNER JOIN team tm ON m.team_id = tm.team_id
INNER JOIN App_user u ON m.user_id = u.user_id
ORDER BY tm.team_name, u.email;

-- 10
SELECT t.ticket_number, tm.team_name,u.email AS technician_email, ta.responsibility AS assignment_role
FROM ticket t
INNER JOIN team tm ON t.team_id = tm.team_id
INNER JOIN ticket_assignment ta ON t.ticket_id = ta.ticket_id
INNER JOIN app_user u ON ta.technician_id = u.user_id
ORDER BY t.ticket_number, u.email;

-- 11
SELECT t.ticket_number, a.asset_tag, s.breached FROM ticket t
LEFT JOIN asset a ON t.asset_id = a.asset_id
LEFT JOIN ticket_sla s ON t.ticket_id = s.ticket_id ORDER BY t.ticket_number;

-- 12
SELECT t.ticket_number, c.content AS internal_comment, u.email AS author_email
FROM ticket t
LEFT JOIN ticket_comment c ON t.ticket_id = c.ticket_id AND c.is_internal = 1
LEFT JOIN app_user u ON c.user_id = u.user_id
ORDER BY t.ticket_number;