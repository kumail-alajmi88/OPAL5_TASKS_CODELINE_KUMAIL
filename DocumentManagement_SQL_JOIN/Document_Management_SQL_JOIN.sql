-- 1
SELECT d.title AS document_title, f.folder_name
FROM document d
INNER JOIN folder f ON d.folder_id = f.folder_id
ORDER BY d.title;

-- 2
SELECT d.title AS document_title, f.folder_name, dp.department_name
FROM document d
INNER JOIN folder f ON d.folder_id = f.folder_id
INNER JOIN department dp ON f.department_id = dp.department_id
ORDER BY d.title;

-- 3
SELECT f.folder_name, d.title AS document_title FROM folder f
LEFT JOIN document d ON f.folder_id = d.folder_id
ORDER BY f.folder_name, d.title;

-- 4
SELECT f.folder_id, f.folder_name FROM folder f
LEFT JOIN document d ON f.folder_id = d.folder_id
WHERE d.document_id IS NULL
ORDER BY f.folder_name;

-- 5
SELECT u.email AS user_email, s.permission_level FROM document_share s
RIGHT JOIN app_user u ON s.user_id = u.user_id
ORDER BY u.email;

-- 6
SELECT f.folder_name, d.title AS document_title FROM folder f
FULL OUTER JOIN document d ON f.folder_id = d.folder_id
ORDER BY f.folder_name, d.title;

-- 7
SELECT r.role_name, dp.department_name FROM role r
CROSS JOIN department dp
ORDER BY r.role_name, dp.department_name;

-- 8
SELECT child.folder_name AS child_folder, parent.folder_name AS parent_folder
FROM folder child
INNER JOIN folder parent ON child.parent_folder_id = parent.folder_id
ORDER BY parent.folder_name, child.folder_name;

-- 9
SELECT g.group_name, u.email AS member_email, m.group_role
FROM group_member m
INNER JOIN user_group g ON m.group_id = g.group_id
INNER JOIN app_user u ON m.user_id = u.user_id
ORDER BY g.group_name, u.email;

-- 10
SELECT d.title AS document_title, v.version_number, u.email AS uploader_email, dp.department_name AS uploader_department
FROM document_version v
INNER JOIN document d ON v.document_id = d.document_id
INNER JOIN app_user u ON v.uploaded_by = u.user_id
INNER JOIN department dp ON u.department_id = dp.department_id
ORDER BY d.title, v.version_number;

-- 11
SELECT d.title AS document_title, recipient.email AS share_email, holder.email AS lock_email
FROM document d
LEFT JOIN document_share s ON d.document_id = s.document_id
LEFT JOIN app_user recipient ON s.user_id = recipient.user_id
LEFT JOIN document_lock l ON d.document_id = l.document_id
LEFT JOIN app_user holder ON l.locked_by = holder.user_id
ORDER BY d.title, recipient.email;

-- 12
SELECT d.title AS document_title, u.email AS share_email, s.permission_level
FROM document d
LEFT JOIN document_share s ON d.document_id = s.document_id AND s.is_active = 1
LEFT JOIN app_user u ON s.user_id = u.user_id
ORDER BY d.title, u.email;