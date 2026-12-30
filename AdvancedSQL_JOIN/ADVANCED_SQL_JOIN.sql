USE document_management;
-- 1.1
SELECT d.title, f.folder_name, p.folder_name AS parent_folder, dp.department_name
FROM document d
INNER JOIN folder f ON d.folder_id = f.folder_id
LEFT JOIN folder p ON f.parent_folder_id = p.folder_id
INNER JOIN department dp ON f.department_id = dp.department_id
ORDER BY d.title;

-- 1.2
SELECT d.title, u.email AS shared_with, u.department_id AS user_department, f.department_id AS folder_department
FROM document_share s
INNER JOIN app_user u ON s.user_id = u.user_id
INNER JOIN document d ON s.document_id = d.document_id
INNER JOIN folder f ON d.folder_id = f.folder_id
WHERE u.department_id <> f.department_id ORDER BY d.title, u.email;

-- 1.3
SELECT d.document_id, d.title, d.current_version_no FROM document d
LEFT JOIN document_version v ON v.document_id = d.document_id AND v.version_number = d.current_version_no
WHERE v.version_id IS NULL
ORDER BY d.document_id;

-- 1.4
SELECT DISTINCT u.user_id, u.first_name, u.email FROM group_member gm
INNER JOIN app_user u ON gm.user_id = u.user_id
LEFT JOIN document_share s ON s.user_id = gm.user_id AND s.is_active = 1 AND (s.expires_at IS NULL OR s.expires_at > CURRENT_TIMESTAMP)
WHERE s.share_id IS NULL ORDER BY u.user_id;

USE HelpDeskSystemDB;
-- 2.1
SELECT t.ticket_number, u.department_id AS requester_department, tm.department_id AS team_department
FROM ticket t
INNER JOIN app_user u ON t.requester_id = u.user_id
INNER JOIN team tm ON t.team_id = tm.team_id
WHERE u.department_id <> tm.department_id ORDER BY t.ticket_number;

-- 2.2
SELECT t.ticket_number, u.email AS technician_email FROM ticket_assignment a
INNER JOIN ticket t ON a.ticket_id = t.ticket_id
INNER JOIN app_user u ON a.technician_id = u.user_id
LEFT JOIN ticket_comment c ON c.ticket_id = a.ticket_id AND c.user_id = a.technician_id
WHERE c.comment_id IS NULL
ORDER BY t.ticket_number, u.email;

-- 2.3
SELECT t.ticket_number, u1.email AS technician_1, u2.email AS technician_2
FROM ticket_assignment a1
INNER JOIN ticket_assignment a2 ON a1.ticket_id = a2.ticket_id AND a1.technician_id < a2.technician_id
INNER JOIN ticket t ON a1.ticket_id = t.ticket_id
INNER JOIN app_user u1 ON a1.technician_id = u1.user_id
INNER JOIN app_user u2 ON a2.technician_id = u2.user_id
ORDER BY t.ticket_number;

-- 2.4
SELECT tm.team_id, tm.team_name FROM team tm
LEFT JOIN ticket t ON t.team_id = tm.team_id AND t.status = 'Open'
WHERE t.ticket_id IS NULL ORDER BY tm.team_name;
