create Database HelpDeskSystemDB;

-- DROP: children first, so no foreign key still points at a dropped table
DROP TABLE IF EXISTS ticket_comment;
DROP TABLE IF EXISTS ticket_assignment;
DROP TABLE IF EXISTS ticket_sla;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS asset;
DROP TABLE IF EXISTS team_member;
DROP TABLE IF EXISTS team;
DROP TABLE IF EXISTS app_user;
DROP TABLE IF EXISTS department;
DROP TABLE IF EXISTS role;


-- CREATE: parents first
CREATE TABLE role (
    role_id      INT IDENTITY(1,1) PRIMARY KEY,
    role_name    VARCHAR(50)  NOT NULL,
    description  VARCHAR(255) NULL,
    created_at   DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_role_role_name UNIQUE (role_name)
);

CREATE TABLE department (
    department_id    INT IDENTITY(1,1) PRIMARY KEY,
    department_name  VARCHAR(100) NOT NULL,
    location         VARCHAR(100) NULL,
    created_at       DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_department_department_name UNIQUE (department_name)
);

CREATE TABLE App_user (
    user_id        INT IDENTITY(1,1) PRIMARY KEY,
    role_id        INT          NOT NULL,
    department_id  INT          NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    phone          VARCHAR(20)  NULL,
    is_active      BIT          NOT NULL DEFAULT 1,
    created_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_app_user_email UNIQUE (email),
    CONSTRAINT fk_app_user_role FOREIGN KEY (role_id)
        REFERENCES role (role_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_app_user_department FOREIGN KEY (department_id)
        REFERENCES department (department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);


CREATE TABLE team (
    team_id        INT IDENTITY(1,1) PRIMARY KEY,
    department_id  INT          NOT NULL,
    team_name      VARCHAR(100) NOT NULL,
    description    VARCHAR(255) NULL,
    created_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_team_team_name UNIQUE (team_name),
    CONSTRAINT fk_team_department FOREIGN KEY (department_id)
        REFERENCES department (department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE team_member (
    team_member_id  INT IDENTITY(1,1) PRIMARY KEY,
    team_id         INT         NOT NULL,
    user_id         INT         NOT NULL,
    team_role       VARCHAR(50) NOT NULL DEFAULT 'Member',
    joined_at       DATE        NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    is_active       BIT         NOT NULL DEFAULT 1,
    CONSTRAINT uq_team_member_team_user UNIQUE (team_id, user_id),
    CONSTRAINT ck_team_member_team_role
        CHECK (team_role IN ('Lead', 'Technician', 'Member')),
    CONSTRAINT fk_team_member_team FOREIGN KEY (team_id)
        REFERENCES team (team_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_team_member_app_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE TABLE asset (
    asset_id       INT IDENTITY(1,1) PRIMARY KEY,
    asset_tag      VARCHAR(50)  NOT NULL,
    asset_type     VARCHAR(50)  NOT NULL,
    serial_number  VARCHAR(100) NULL,
    model          VARCHAR(100) NULL,
    status         VARCHAR(30)  NOT NULL DEFAULT 'In Stock',
    assigned_to    INT          NULL,
    purchased_at   DATE         NULL,
    CONSTRAINT uq_asset_asset_tag UNIQUE (asset_tag),
    CONSTRAINT ck_asset_status
        CHECK (status IN ('In Stock', 'Assigned', 'In Repair', 'Retired')),
    CONSTRAINT fk_asset_app_user FOREIGN KEY (assigned_to)
        REFERENCES app_user (user_id) ON DELETE SET NULL ON UPDATE NO ACTION
);

CREATE TABLE ticket (
    ticket_id      INT IDENTITY(1,1) PRIMARY KEY,
    ticket_number  VARCHAR(30)  NOT NULL,
    requester_id   INT          NOT NULL,
    team_id        INT          NOT NULL,
    asset_id       INT          NULL,
    title          VARCHAR(200) NOT NULL,
    description    VARCHAR(MAX) NOT NULL,
    category       VARCHAR(50)  NOT NULL,
    priority       VARCHAR(20)  NOT NULL DEFAULT 'Medium',
    status         VARCHAR(30)  NOT NULL DEFAULT 'Open',
    created_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at      DATETIME2    NULL,
    CONSTRAINT uq_ticket_ticket_number UNIQUE (ticket_number),
    CONSTRAINT ck_ticket_category
        CHECK (category IN ('Hardware', 'Software', 'Network', 'Access', 'Other')),
    CONSTRAINT ck_ticket_priority
        CHECK (priority IN ('Low', 'Medium', 'High', 'Critical')),
    CONSTRAINT ck_ticket_status
        CHECK (status IN ('Open', 'In Progress', 'On Hold', 'Resolved', 'Closed')),
    CONSTRAINT fk_ticket_app_user FOREIGN KEY (requester_id)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_team FOREIGN KEY (team_id)
        REFERENCES team (team_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_asset FOREIGN KEY (asset_id)
        REFERENCES asset (asset_id) ON DELETE SET NULL ON UPDATE NO ACTION
);


CREATE TABLE ticket_sla (
    sla_id                 INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id              INT       NOT NULL,
    target_response_min    INT       NOT NULL,
    target_resolution_min  INT       NOT NULL,
    first_response_at      DATETIME2 NULL,
    resolved_at            DATETIME2 NULL,
    breached               BIT       NOT NULL DEFAULT 0,
    CONSTRAINT uq_ticket_sla_ticket_id UNIQUE (ticket_id),
    CONSTRAINT fk_ticket_sla_ticket FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE TABLE ticket_assignment (
    assignment_id   INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id       INT         NOT NULL,
    technician_id   INT         NOT NULL,
    assigned_by     INT         NOT NULL,
    assigned_at     DATETIME2   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responsibility  VARCHAR(50) NOT NULL DEFAULT 'Primary',
    status          VARCHAR(50) NOT NULL DEFAULT 'Assigned',
    CONSTRAINT uq_ticket_assignment_ticket_technician UNIQUE (ticket_id, technician_id),
    CONSTRAINT ck_ticket_assignment_responsibility
        CHECK (responsibility IN ('Primary', 'Secondary', 'Observer')),
    CONSTRAINT ck_ticket_assignment_status
        CHECK (status IN ('Assigned', 'In Progress', 'Completed', 'Released')),
    CONSTRAINT fk_ticket_assignment_ticket FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_technician FOREIGN KEY (technician_id)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_assigned_by FOREIGN KEY (assigned_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_comment (
    comment_id   INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id    INT          NOT NULL,
    user_id      INT          NOT NULL,
    content      VARCHAR(MAX) NOT NULL,
    is_internal  BIT          NOT NULL DEFAULT 1,
    created_at   DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ticket_comment_ticket FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_comment_app_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);



-- ALTER: cross-column rules
ALTER TABLE ticket ADD CONSTRAINT ck_ticket_closed_at
    CHECK ((status = 'Closed' AND closed_at IS NOT NULL)
        OR (status <> 'Closed' AND closed_at IS NULL));

ALTER TABLE ticket_sla ADD CONSTRAINT ck_ticket_sla_targets
    CHECK (target_response_min > 0
           AND target_resolution_min >= target_response_min);


-- INDEXES
CREATE UNIQUE INDEX uq_asset_serial_number ON asset (serial_number)
    WHERE serial_number IS NOT NULL;

CREATE INDEX idx_app_user_role_id         ON app_user (role_id);
CREATE INDEX idx_app_user_department_id   ON app_user (department_id);
CREATE INDEX idx_team_department_id       ON team (department_id);
CREATE INDEX idx_team_member_user_id      ON team_member (user_id);
CREATE INDEX idx_asset_assigned_to        ON asset (assigned_to);
CREATE INDEX idx_ticket_requester_id      ON ticket (requester_id);
CREATE INDEX idx_ticket_team_status       ON ticket (team_id, status);
CREATE INDEX idx_ticket_asset_id          ON ticket (asset_id);
CREATE INDEX idx_ticket_status            ON ticket (status);
CREATE INDEX idx_ticket_created_at        ON ticket (created_at);
CREATE INDEX idx_ticket_assignment_tech   ON ticket_assignment (technician_id);
CREATE INDEX idx_ticket_assignment_by     ON ticket_assignment (assigned_by);
CREATE INDEX idx_ticket_comment_ticket_id ON ticket_comment (ticket_id);
CREATE INDEX idx_ticket_comment_user_id   ON ticket_comment (user_id);
