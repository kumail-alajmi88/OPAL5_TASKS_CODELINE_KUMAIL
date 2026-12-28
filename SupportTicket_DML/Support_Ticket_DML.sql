SET IDENTITY_INSERT role ON;
INSERT INTO role (role_id, role_name) VALUES (1,'Admin'), (2,'Agent'), (3,'Customer');
SET IDENTITY_INSERT role OFF;

SET IDENTITY_INSERT app_user ON;
INSERT INTO app_user (user_id, role_id, first_name, last_name, email, password_hash)
VALUES (1,2,'Ana','Sample','ana@example.com','dummy'),
       (2,2,'Ben','Sample','ben@example.com','dummy'),
       (3,3,'Cara','Sample','cara@example.com','dummy'),
       (4,3,'Dan','Sample','dan@example.com','dummy');
SET IDENTITY_INSERT app_user OFF;

SET IDENTITY_INSERT customer_profile ON;
INSERT INTO customer_profile (profile_id, user_id, company_name)
VALUES (10,3,'Acme'), (11,4,'Globex');
SET IDENTITY_INSERT customer_profile OFF;

SET IDENTITY_INSERT ticket_category ON;
INSERT INTO ticket_category (category_id, category_name, parent_category_id)
VALUES (1,'Billing',NULL), (2,'Invoice',1), (3,'Technical',NULL);
SET IDENTITY_INSERT ticket_category OFF;

-- Paused so the sample can hold a Closed ticket with no closed_at (Task 11)
ALTER TABLE ticket NOCHECK CONSTRAINT ck_ticket_closed_at;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, category_id,
                    subject, description, channel, status)
VALUES (100,'T-100',3,2,'Wrong invoice','Amount is wrong','Email','Open'),
       (101,'T-101',4,3,'Login problem','Cannot log in','Web','Closed');
SET IDENTITY_INSERT ticket OFF;

INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
VALUES (100,1,1,'Primary'), (101,2,1,'Primary');

SET IDENTITY_INSERT tag ON;
INSERT INTO tag (tag_id, tag_name) VALUES (1,'urgent'), (2,'billing'), (3,'vip');
SET IDENTITY_INSERT tag OFF;

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES (100,1,1), (100,2,1), (101,3,2);

SET IDENTITY_INSERT ticket_message ON;
INSERT INTO ticket_message (message_id, ticket_id, author_id, message_body, is_internal)
VALUES (1,100,3,'Please check my invoice',0), (2,100,1,'Check the billing system',1);
SET IDENTITY_INSERT ticket_message OFF;

SET IDENTITY_INSERT ticket_attachment ON;
INSERT INTO ticket_attachment (attachment_id, message_id, uploaded_by,
                               file_name, file_path, file_type, file_size_bytes)
VALUES (1,1,3,'invoice.pdf','/files/invoice.pdf','pdf',2000),
       (2,2,1,'notes.txt','/files/notes.txt','txt',100);
SET IDENTITY_INSERT ticket_attachment OFF;

-- TASK 1: customer user and profile
INSERT INTO app_user (role_id, first_name, last_name, email, password_hash)
VALUES (3,'Eva','Sample','eva@example.com','dummy');

INSERT INTO customer_profile (user_id, company_name, country)
SELECT user_id, 'Initech', 'Oman' FROM app_user WHERE email = 'eva@example.com';

-- TASK 2: parent and child category
INSERT INTO ticket_category (category_name) VALUES ('Account');

INSERT INTO ticket_category (category_name, parent_category_id)
SELECT 'Password Reset', category_id
FROM ticket_category WHERE category_name = 'Account';

-- TASK 3: ticket
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
SELECT 'T-102', u.user_id, c.category_id, 'Reset password', 'Reset link not received'
FROM app_user u, ticket_category c
WHERE u.email = 'eva@example.com' AND c.category_name = 'Password Reset';

-- TASK 4: two assignments for one ticket
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
SELECT ticket_id, 1, 1, 'Primary' FROM ticket WHERE ticket_number = 'T-102';
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
SELECT ticket_id, 2, 1, 'Secondary' FROM ticket WHERE ticket_number = 'T-102';

-- TASK 5: new tag linked to two tickets
INSERT INTO tag (tag_name) VALUES ('follow-up');

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
SELECT t.ticket_id, g.tag_id, 1
FROM ticket t, tag g
WHERE t.ticket_number IN ('T-100','T-101') AND g.tag_name = 'follow-up';

-- TASK 6: public and internal message
INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
SELECT ticket_id, 1, 'We sent a new reset link', 0 FROM ticket WHERE ticket_number = 'T-102';
INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
SELECT ticket_id, 2, 'Email server was delayed', 1 FROM ticket WHERE ticket_number = 'T-102';

-- TASK 7: attachment
INSERT INTO ticket_attachment (message_id, uploaded_by, file_name, file_path,
                               file_type, file_size_bytes)
SELECT message_id, author_id, 'guide.pdf', '/files/guide.pdf', 'pdf', 500
FROM ticket_message WHERE message_body = 'We sent a new reset link';

-- TASK 8: requester email, category and agent count
SELECT t.ticket_number, u.email AS requester_email, c.category_name,
       COUNT(a.assignment_id) AS agent_count
FROM ticket t
JOIN app_user u ON u.user_id = t.requester_id
JOIN ticket_category c ON c.category_id = t.category_id
LEFT JOIN ticket_assignment a ON a.ticket_id = t.ticket_id
GROUP BY t.ticket_number, u.email, c.category_name
ORDER BY t.ticket_number;

-- TASK 9: tag count, including zero
SELECT t.ticket_number, COUNT(tt.tag_id) AS tag_count
FROM ticket t
LEFT JOIN ticket_tag tt ON tt.ticket_id = t.ticket_id
GROUP BY t.ticket_number
ORDER BY t.ticket_number;

-- TASK 10: message thread
SELECT m.message_id, u.first_name AS author, m.message_body,
       m.is_internal, m.created_at
FROM ticket_message m
JOIN app_user u ON u.user_id = m.author_id
JOIN ticket t ON t.ticket_id = m.ticket_id
WHERE t.ticket_number = 'T-102'
ORDER BY m.created_at, m.message_id;

-- Agent workload (HAVING and EXISTS)
SELECT u.first_name AS agent, COUNT(*) AS ticket_count
FROM app_user u
JOIN ticket_assignment a ON a.agent_id = u.user_id
WHERE EXISTS (SELECT 1 FROM role r
              WHERE r.role_id = u.role_id AND r.role_name = 'Agent')
GROUP BY u.user_id, u.first_name
HAVING COUNT(*) >= 1
ORDER BY ticket_count DESC;

-- DELETE: remove one tag link
DELETE FROM ticket_tag
WHERE ticket_id = 101
  AND tag_id IN (SELECT tag_id FROM tag WHERE tag_name = 'follow-up');

-- TASK 11: fill missing closed_at
UPDATE ticket
SET closed_at = CURRENT_TIMESTAMP, updated_at = CURRENT_TIMESTAMP
WHERE status = 'Closed' AND closed_at IS NULL;

ALTER TABLE ticket WITH CHECK CHECK CONSTRAINT ck_ticket_closed_at;

-- TASK 12A: COMMIT
SET XACT_ABORT ON;
BEGIN TRANSACTION;
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-103',3,1,'Refund','Need a refund');
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by)
SELECT ticket_id, 1, 1 FROM ticket WHERE ticket_number = 'T-103';
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
SELECT ticket_id, 2, 1 FROM ticket WHERE ticket_number = 'T-103';
COMMIT TRANSACTION;

-- TASK 12B: ROLLBACK on duplicate tag
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
    VALUES ('T-104',4,3,'Slow app','App is slow');
    INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by)
    SELECT ticket_id, 2, 1 FROM ticket WHERE ticket_number = 'T-104';
    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
    SELECT ticket_id, 1, 1 FROM ticket WHERE ticket_number = 'T-104';
    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)   -- duplicate
    SELECT ticket_id, 1, 1 FROM ticket WHERE ticket_number = 'T-104';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT CONCAT('Rolled back: ', ERROR_MESSAGE());
END CATCH;

SELECT ticket_number FROM ticket
WHERE ticket_number IN ('T-103','T-104');