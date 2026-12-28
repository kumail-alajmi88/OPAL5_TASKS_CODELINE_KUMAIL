
SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name)
VALUES (1,'Admin'), (2,'Manager'), (3,'Technician'), (4,'Requester');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name)
VALUES (1,'IT'), (2,'Finance'), (3,'HR');
SET IDENTITY_INSERT department OFF;

SET IDENTITY_INSERT app_user ON;
INSERT INTO app_user (user_id, role_id, department_id, first_name, last_name, email, password_hash)
VALUES (1,2,1,'Ana','Sample','ana@example.com','dummy'),
       (2,3,1,'Ben','Sample','ben@example.com','dummy'),
       (3,4,2,'Cara','Sample','cara@example.com','dummy');
SET IDENTITY_INSERT app_user OFF;

SET IDENTITY_INSERT team ON;
INSERT INTO team (team_id, department_id, team_name)
VALUES (10,1,'Network'), (11,1,'Applications');
SET IDENTITY_INSERT team OFF;

INSERT INTO team_member (team_id, user_id, team_role)
VALUES (10,2,'Lead'), (11,1,'Member');

SET IDENTITY_INSERT asset ON;
INSERT INTO asset (asset_id, asset_tag, asset_type, status, assigned_to)
VALUES (200,'LAP-01','Laptop','Assigned',3), (201,'MON-02','Monitor','In Stock',NULL);
SET IDENTITY_INSERT asset OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, team_id, asset_id,
                    title, description, category, priority, status, closed_at)
VALUES (300,'INC-100',3,10,200,'Network down','No connection','Network','High','Open',NULL),
       (301,'REQ-101',1,11,NULL,'Access request','Need access','Access','Low','Closed',CURRENT_TIMESTAMP);
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_sla ON;
INSERT INTO ticket_sla (sla_id, ticket_id, target_response_min, target_resolution_min, breached)
VALUES (400,300,60,480,0), (401,301,120,1440,0);
SET IDENTITY_INSERT ticket_sla OFF;

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES (300,2,1,'Primary'), (301,2,1,'Secondary');

SET IDENTITY_INSERT ticket_comment ON;
INSERT INTO ticket_comment (comment_id, ticket_id, user_id, content, is_internal)
VALUES (1,300,2,'Checking the switch',1), (2,300,3,'Still not working',0);
SET IDENTITY_INSERT ticket_comment OFF;


-- TASK 1
DECLARE @dept INT, @team INT, @user INT;
INSERT INTO department (department_name) VALUES ('Operations');
SET @dept = SCOPE_IDENTITY();
INSERT INTO team (department_id, team_name) VALUES (@dept, 'Field Support');
SET @team = SCOPE_IDENTITY();
INSERT INTO app_user (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (3, @dept, 'Dan', 'Sample', 'dan@example.com', 'dummy');
SET @user = SCOPE_IDENTITY();
INSERT INTO team_member (team_id, user_id, team_role) VALUES (@team, @user, 'Technician');

-- TASK 2
DECLARE @asset INT, @ticket INT;
INSERT INTO asset (asset_tag, asset_type, status, assigned_to)
VALUES ('LAP-03', 'Laptop', 'Assigned', 3);
SET @asset = SCOPE_IDENTITY();
INSERT INTO ticket (ticket_number, requester_id, team_id, asset_id, title, description, category, priority)
VALUES ('INC-102', 3, 10, @asset, 'Laptop fault', 'Will not start', 'Hardware', 'High');
SET @ticket = SCOPE_IDENTITY();
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (@ticket, 60, 480);

-- TASK 3
DECLARE @ticket INT;
INSERT INTO ticket (ticket_number, requester_id, team_id, asset_id, title, description, category)
VALUES ('INC-103', 3, 11, NULL, 'App error', 'Error on login', 'Software');
SET @ticket = SCOPE_IDENTITY();
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (@ticket, 120, 960);

-- TASK 4
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
SELECT t.ticket_id, u.user_id, 1,
       CASE WHEN u.user_id = 2 THEN 'Primary' ELSE 'Secondary' END
FROM ticket t CROSS JOIN app_user u
WHERE t.ticket_number = 'INC-102' AND u.role_id = 3;

-- TASK 5
INSERT INTO ticket_comment (ticket_id, user_id, content, is_internal)
SELECT ticket_id, 2, 'Internal: battery suspected', 1 FROM ticket WHERE ticket_number = 'INC-102';
INSERT INTO ticket_comment (ticket_id, user_id, content, is_internal)
SELECT ticket_id, 2, 'We are checking your laptop', 0 FROM ticket WHERE ticket_number = 'INC-102';
SELECT comment_id, ticket_id, content, is_internal FROM ticket_comment ORDER BY comment_id;

-- TASK 6
SELECT t.ticket_id, t.ticket_number, t.title,
       u.first_name AS requester_name, tm.team_name
FROM ticket t
JOIN app_user u ON u.user_id = t.requester_id
JOIN team tm ON tm.team_id = t.team_id
WHERE t.status = 'Open' AND t.priority = 'High'
ORDER BY t.ticket_id;

-- TASK 7
SELECT ticket_id, COUNT(*) AS comment_count
FROM ticket_comment
GROUP BY ticket_id
ORDER BY ticket_id;

-- TASK 8
SELECT a.asset_id, a.asset_tag, a.asset_type
FROM asset a
LEFT JOIN ticket t ON t.asset_id = a.asset_id
WHERE t.ticket_id IS NULL
ORDER BY a.asset_id;

-- TASK 9
SELECT u.user_id, u.first_name AS technician, COUNT(ta.ticket_id) AS ticket_count
FROM app_user u
LEFT JOIN ticket_assignment ta ON ta.technician_id = u.user_id
WHERE u.role_id IN (SELECT role_id FROM role WHERE role_name = 'Technician')
GROUP BY u.user_id, u.first_name
ORDER BY ticket_count DESC;

-- TASK 10
UPDATE ticket SET status = 'In Progress', updated_at = CURRENT_TIMESTAMP
WHERE ticket_id = 300;
UPDATE ticket_sla SET first_response_at = CURRENT_TIMESTAMP
WHERE ticket_id = 300;

-- TASK 11
DELETE FROM ticket_comment WHERE ticket_id = 301;
DELETE FROM ticket_assignment WHERE ticket_id = 301;
DELETE FROM ticket_sla WHERE ticket_id = 301;
DELETE FROM ticket WHERE ticket_id = 301;

-- TASK 12A: COMMIT
SET XACT_ABORT ON;
BEGIN TRANSACTION;
DECLARE @ticket INT;
INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category)
VALUES ('INC-104', 3, 10, 'VPN issue', 'VPN fails', 'Network');
SET @ticket = SCOPE_IDENTITY();
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (@ticket, 60, 480);
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES (@ticket, 2, 1, 'Primary');
COMMIT TRANSACTION;

-- TASK 12B: ROLLBACK
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @ticket INT;
    INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category)
    VALUES ('INC-105', 3, 10, 'Printer issue', 'Cannot print', 'Hardware');
    SET @ticket = SCOPE_IDENTITY();
    INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
    VALUES (@ticket, 60, 480);
    INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
    VALUES (@ticket, 2, 1, 'Primary');
    INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
    VALUES (@ticket, 2, 1, 'Secondary');   -- intentional duplicate
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT CONCAT('Rolled back: ', ERROR_MESSAGE());
END CATCH;

SELECT ticket_number FROM ticket
WHERE ticket_number IN ('INC-104', 'INC-105');