CREATE DATABASE support_ticket;

CREATE TABLE role (
    role_id      INT IDENTITY(1,1) PRIMARY KEY,
    role_name    VARCHAR(50)  NOT NULL,
    description  VARCHAR(255) NULL,
    created_at   DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_role_role_name UNIQUE (role_name)
);

CREATE TABLE app_user (
    user_id        INT IDENTITY(1,1) PRIMARY KEY,
    role_id        INT          NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    phone          VARCHAR(20)  NULL,
    is_active      BIT          NOT NULL DEFAULT 1,
    created_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_app_user_email UNIQUE (email),
    CONSTRAINT fk_app_user_role FOREIGN KEY (role_id)
        REFERENCES role (role_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE customer_profile (
    profile_id          INT IDENTITY(1,1) PRIMARY KEY,
    user_id             INT          NOT NULL,
    company_name        VARCHAR(150) NULL,
    country             VARCHAR(80)  NULL,
    preferred_language  VARCHAR(30)  NOT NULL DEFAULT 'English',
    created_at          DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_customer_profile_user_id UNIQUE (user_id),
    CONSTRAINT fk_customer_profile_app_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE TABLE ticket_category (
    category_id         INT IDENTITY(1,1) PRIMARY KEY,
    category_name       VARCHAR(100) NOT NULL,
    description         VARCHAR(255) NULL,
    parent_category_id  INT          NULL,
    is_active           BIT          NOT NULL DEFAULT 1,
    CONSTRAINT uq_ticket_category_name UNIQUE (category_name),
    CONSTRAINT fk_ticket_category_parent FOREIGN KEY (parent_category_id)
        REFERENCES ticket_category (category_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket (
    ticket_id      INT IDENTITY(1,1) PRIMARY KEY,
    ticket_number  VARCHAR(30)  NOT NULL,
    requester_id   INT          NOT NULL,
    category_id    INT          NOT NULL,
    subject        VARCHAR(150) NOT NULL,
    description    VARCHAR(MAX) NOT NULL,
    channel        VARCHAR(20)  NOT NULL DEFAULT 'Web',
    priority       VARCHAR(20)  NOT NULL DEFAULT 'Medium',
    status         VARCHAR(30)  NOT NULL DEFAULT 'Open',
    created_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at      DATETIME2    NULL,
    CONSTRAINT uq_ticket_ticket_number UNIQUE (ticket_number),
    CONSTRAINT ck_ticket_channel CHECK (channel IN ('Web', 'Email', 'Phone', 'Chat')),
    CONSTRAINT ck_ticket_priority CHECK (priority IN ('Low', 'Medium', 'High', 'Urgent')),
    CONSTRAINT ck_ticket_status
        CHECK (status IN ('Open', 'In Progress', 'Resolved', 'Closed')),
    CONSTRAINT ck_ticket_closed_at
        CHECK ((status = 'Closed' AND closed_at IS NOT NULL)
            OR (status <> 'Closed' AND closed_at IS NULL)),
    CONSTRAINT fk_ticket_app_user FOREIGN KEY (requester_id)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_category FOREIGN KEY (category_id)
        REFERENCES ticket_category (category_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_assignment (
    assignment_id   INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id       INT         NOT NULL,
    agent_id        INT         NOT NULL,
    assigned_by     INT         NOT NULL,
    assigned_at     DATETIME2   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responsibility  VARCHAR(50) NOT NULL DEFAULT 'Primary',
    is_active       BIT         NOT NULL DEFAULT 1,
    CONSTRAINT uq_ticket_assignment_ticket_agent UNIQUE (ticket_id, agent_id),
    CONSTRAINT ck_ticket_assignment_responsibility
        CHECK (responsibility IN ('Primary', 'Secondary')),
    CONSTRAINT fk_ticket_assignment_ticket FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_agent FOREIGN KEY (agent_id)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_assigned_by FOREIGN KEY (assigned_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE tag (
    tag_id       INT IDENTITY(1,1) PRIMARY KEY,
    tag_name     VARCHAR(50)  NOT NULL,
    description  VARCHAR(255) NULL,
    created_at   DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_tag_tag_name UNIQUE (tag_name)
);

CREATE TABLE ticket_tag (
    ticket_tag_id  INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id      INT       NOT NULL,
    tag_id         INT       NOT NULL,
    tagged_by      INT       NOT NULL,
    tagged_at      DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_ticket_tag_ticket_tag UNIQUE (ticket_id, tag_id),
    CONSTRAINT fk_ticket_tag_ticket FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_tag_tag FOREIGN KEY (tag_id)
        REFERENCES tag (tag_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_tag_app_user FOREIGN KEY (tagged_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_message (
    message_id    INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id     INT          NOT NULL,
    author_id     INT          NOT NULL,
    message_body  VARCHAR(MAX) NOT NULL,
    is_internal   BIT          NOT NULL DEFAULT 0,
    created_at    DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at    DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ticket_message_ticket FOREIGN KEY (ticket_id)
        REFERENCES ticket (ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_message_app_user FOREIGN KEY (author_id)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_attachment (
    attachment_id    INT IDENTITY(1,1) PRIMARY KEY,
    message_id       INT          NOT NULL,
    uploaded_by      INT          NOT NULL,
    file_name        VARCHAR(255) NOT NULL,
    file_path        VARCHAR(500) NOT NULL,
    file_type        VARCHAR(50)  NOT NULL,
    file_size_bytes  BIGINT       NOT NULL,
    uploaded_at      DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_ticket_attachment_size CHECK (file_size_bytes >= 0),
    CONSTRAINT fk_ticket_attachment_message FOREIGN KEY (message_id)
        REFERENCES ticket_message (message_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_attachment_app_user FOREIGN KEY (uploaded_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);
