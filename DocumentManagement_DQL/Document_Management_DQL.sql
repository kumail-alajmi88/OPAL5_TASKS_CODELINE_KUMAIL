
-- 1
SELECT * FROM app_user;

-- 2
SELECT folder_name AS folder_name FROM folder ORDER BY folder_name ASC;

-- 3
SELECT folder_id, folder_name FROM folder WHERE parent_folder_id IS NULL;

-- 4
SELECT folder_id, folder_name FROM folder WHERE department_id = 1 ORDER BY folder_id ASC;

-- 5
SELECT document_id, title FROM document WHERE created_by = 2 ORDER BY title ASC;

-- 6
SELECT title, current_version_no FROM document WHERE current_version_no > 0;

-- 7
SELECT title FROM document WHERE title LIKE 'A%';

-- 8
SELECT title FROM document WHERE title LIKE '%o%';

-- 9
SELECT user_id, first_name FROM app_user WHERE first_name LIKE '%n';

-- 10
SELECT document_id, user_id, permission_level, expires_at FROM document_share WHERE permission_level = 'View' ORDER BY document_id ASC;

-- 11
SELECT TOP 2 title, current_version_no FROM document ORDER BY current_version_no DESC, document_id ASC;

-- 12
SELECT TOP 1 version_id, document_id, version_number FROM document_version WHERE document_id = 200 ORDER BY version_number DESC;

