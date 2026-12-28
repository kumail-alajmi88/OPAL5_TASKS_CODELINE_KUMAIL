SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name) VALUES (1,'Admin'), (2,'Manager'), (3,'Viewer');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name) VALUES (1,'Finance'), (2,'IT');
SET IDENTITY_INSERT department OFF;

SET IDENTITY_INSERT app_user ON;
INSERT INTO app_user (user_id, role_id, department_id, first_name, last_name, email, password_hash)
VALUES (1,1,2,'Ana','Sample','ana@example.com','dummy'),
       (2,2,1,'Ben','Sample','ben@example.com','dummy'),
       (3,3,1,'Cara','Sample','cara@example.com','dummy');
SET IDENTITY_INSERT app_user OFF;

SET IDENTITY_INSERT user_group ON;
INSERT INTO user_group (group_id, group_name, department_id)
VALUES (10,'Finance',1), (11,'Auditors',1);
SET IDENTITY_INSERT user_group OFF;

INSERT INTO group_member (group_id, user_id, group_role)
VALUES (10,2,'Owner'), (11,3,'Member');

SET IDENTITY_INSERT folder ON;
INSERT INTO folder (folder_id, department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (100,1,NULL,2,'Reports','/Reports'),
       (101,1,100,2,'2026','/Reports/2026'),
       (102,2,NULL,1,'Policies','/Policies');
SET IDENTITY_INSERT folder OFF;

SET IDENTITY_INSERT document ON;
INSERT INTO document (document_id, folder_id, created_by, title)
VALUES (200,101,2,'Annual Report'), (201,102,1,'IT Policy');
SET IDENTITY_INSERT document OFF;

SET IDENTITY_INSERT document_version ON;
INSERT INTO document_version (version_id, document_id, uploaded_by, version_number,
                              file_name, file_path, file_type, file_size_bytes, checksum)
VALUES (300,200,2,1,'annual_v1.pdf','/files/annual_v1.pdf','pdf',1000,'abc'),
       (301,200,2,2,'annual_v2.pdf','/files/annual_v2.pdf','pdf',1200,'def'),
       (302,201,1,1,'policy_v1.pdf','/files/policy_v1.pdf','pdf',800,'ghi');
SET IDENTITY_INSERT document_version OFF;

INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES (200,3,'View',2), (201,2,'Edit',1);

SET IDENTITY_INSERT document_lock ON;
INSERT INTO document_lock (lock_id, document_id, locked_by) VALUES (400,201,2);
SET IDENTITY_INSERT document_lock OFF;

-- TASK 1: department, user, group, member
INSERT INTO department (department_name) VALUES ('Legal');

INSERT INTO app_user (role_id, department_id, first_name, last_name, email, password_hash)
SELECT 3, department_id, 'Dina', 'Sample', 'dina@example.com', 'dummy'
FROM department WHERE department_name = 'Legal';

INSERT INTO user_group (group_name, department_id)
SELECT 'Legal Team', department_id FROM department WHERE department_name = 'Legal';

INSERT INTO group_member (group_id, user_id, group_role)
SELECT g.group_id, u.user_id, 'Member'
FROM user_group g, app_user u
WHERE g.group_name = 'Legal Team' AND u.email = 'dina@example.com';

-- TASK 2: root and child folder
INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
SELECT department_id, NULL, user_id, 'Contracts', '/Contracts'
FROM app_user WHERE email = 'dina@example.com';

INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
SELECT department_id, folder_id, created_by, 'Vendors', '/Contracts/Vendors'
FROM folder WHERE folder_name = 'Contracts';

-- TASK 3: document in the child folder
INSERT INTO document (folder_id, created_by, title)
SELECT folder_id, created_by, 'Vendor Agreement'
FROM folder WHERE folder_name = 'Vendors';

-- TASK 4: two versions
INSERT INTO document_version (document_id, uploaded_by, version_number,
                              file_name, file_path, file_type, file_size_bytes, checksum)
SELECT document_id, created_by, 1, 'vendor_v1.pdf', '/files/vendor_v1.pdf', 'pdf', 500, 'v1hash'
FROM document WHERE title = 'Vendor Agreement';

INSERT INTO document_version (document_id, uploaded_by, version_number,
                              file_name, file_path, file_type, file_size_bytes, checksum)
SELECT document_id, created_by, 2, 'vendor_v2.pdf', '/files/vendor_v2.pdf', 'pdf', 650, 'v2hash'
FROM document WHERE title = 'Vendor Agreement';

-- TASK 5: share with two users
INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
SELECT document_id, 1, 'Edit', created_by FROM document WHERE title = 'Vendor Agreement';

INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
SELECT document_id, 3, 'View', created_by FROM document WHERE title = 'Vendor Agreement';

-- TASK 6: lock
INSERT INTO document_lock (document_id, locked_by, reason)
SELECT document_id, created_by, 'Editing'
FROM document WHERE title = 'Vendor Agreement';

-- TASK 7: folder hierarchy (self-join)
SELECT c.folder_id, p.folder_name AS parent_folder, c.folder_name AS folder
FROM folder c
LEFT JOIN folder p ON p.folder_id = c.parent_folder_id
ORDER BY c.folder_id;

-- TASK 8: documents with folder name and version count
SELECT d.document_id, d.title, f.folder_name, COUNT(v.version_id) AS version_count
FROM document d
JOIN folder f ON f.folder_id = d.folder_id
LEFT JOIN document_version v ON v.document_id = d.document_id
GROUP BY d.document_id, d.title, f.folder_name
ORDER BY d.document_id;

-- Aggregate with HAVING
SELECT document_id, SUM(file_size_bytes) AS total_bytes
FROM document_version
GROUP BY document_id
HAVING COUNT(*) > 1;

-- TASK 9: latest version per document (subquery)
SELECT d.title, v.version_number, v.file_name
FROM document_version v
JOIN document d ON d.document_id = v.document_id
WHERE v.version_number = (SELECT MAX(x.version_number)
                          FROM document_version x
                          WHERE x.document_id = v.document_id)
ORDER BY d.title;


-- TASK 10: active shares for user 3
SELECT d.title, s.permission_level, s.shared_at
FROM document_share s
JOIN document d ON d.document_id = s.document_id
WHERE s.user_id = 3 AND s.is_active = 1
  AND (s.expires_at IS NULL OR s.expires_at > CURRENT_TIMESTAMP)
ORDER BY d.title;

-- TASK 11: current locks and owners
SELECT d.title, u.first_name AS locked_by, l.locked_at, l.expires_at
FROM document_lock l
JOIN document d ON d.document_id = l.document_id
JOIN app_user u ON u.user_id = l.locked_by
WHERE l.expires_at IS NULL OR l.expires_at > CURRENT_TIMESTAMP;

-- UPDATE and DELETE (required by the task objective)
UPDATE document SET status = 'Published', updated_at = CURRENT_TIMESTAMP
WHERE document_id = 200;

DELETE FROM document_lock WHERE document_id = 201;

-- TASK 12A: COMMIT
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @doc INT;
INSERT INTO document (folder_id, created_by, title) VALUES (101, 2, 'Budget 2026');
SET @doc = SCOPE_IDENTITY();
INSERT INTO document_version (document_id, uploaded_by, version_number,
                              file_name, file_path, file_type, file_size_bytes, checksum)
VALUES (@doc,2,1,'budget.pdf','/files/budget.pdf','pdf',900,'budhash');
INSERT INTO document_share (document_id, user_id, shared_by) VALUES (@doc, 3, 2);
COMMIT TRANSACTION;

-- TASK 12B: ROLLBACK on duplicate version
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @doc INT;
    INSERT INTO document (folder_id, created_by, title) VALUES (101, 2, 'Forecast 2027');
    SET @doc = SCOPE_IDENTITY();
    INSERT INTO document_version (document_id, uploaded_by, version_number,
                                  file_name, file_path, file_type, file_size_bytes, checksum)
    VALUES (@doc,2,1,'forecast.pdf','/files/forecast.pdf','pdf',700,'forhash');
    INSERT INTO document_share (document_id, user_id, shared_by) VALUES (@doc, 3, 2);
    INSERT INTO document_version (document_id, uploaded_by, version_number,
                                  file_name, file_path, file_type, file_size_bytes, checksum)
    VALUES (@doc,2,1,'forecast.pdf','/files/forecast.pdf','pdf',700,'forhash');  -- duplicate
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT CONCAT('Rolled back: ', ERROR_MESSAGE());
END CATCH;

SELECT title, current_version_no FROM document
WHERE title IN ('Budget 2026', 'Forecast 2027');