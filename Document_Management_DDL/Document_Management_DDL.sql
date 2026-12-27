CREATE DATABASE document_management;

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

CREATE TABLE app_user (
    user_id        INT IDENTITY(1,1) PRIMARY KEY,
    role_id        INT          NOT NULL,
    department_id  INT          NOT NULL,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(100) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    is_active      BIT          NOT NULL DEFAULT 1,
    created_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_app_user_email UNIQUE (email),
    CONSTRAINT fk_app_user_role FOREIGN KEY (role_id)
        REFERENCES role (role_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_app_user_department FOREIGN KEY (department_id)
        REFERENCES department (department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE user_group (
    group_id       INT IDENTITY(1,1) PRIMARY KEY,
    group_name     VARCHAR(100) NOT NULL,
    department_id  INT          NOT NULL,
    description    VARCHAR(255) NULL,
    created_at     DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_user_group_group_name UNIQUE (group_name),
    CONSTRAINT fk_user_group_department FOREIGN KEY (department_id)
        REFERENCES department (department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE group_member (
    group_member_id  INT IDENTITY(1,1) PRIMARY KEY,
    group_id         INT         NOT NULL,
    user_id          INT         NOT NULL,
    group_role       VARCHAR(50) NOT NULL DEFAULT 'Member',
    joined_at        DATE        NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    is_active        BIT         NOT NULL DEFAULT 1,
    CONSTRAINT uq_group_member_group_user UNIQUE (group_id, user_id),
    CONSTRAINT ck_group_member_group_role CHECK (group_role IN ('Owner', 'Member')),
    CONSTRAINT fk_group_member_user_group FOREIGN KEY (group_id)
        REFERENCES user_group (group_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_group_member_app_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE TABLE folder (
    folder_id         INT IDENTITY(1,1) PRIMARY KEY,
    department_id     INT          NOT NULL,
    parent_folder_id  INT          NULL,
    created_by        INT          NOT NULL,
    folder_name       VARCHAR(150) NOT NULL,
    folder_path       VARCHAR(500) NOT NULL,
    is_public         BIT          NOT NULL DEFAULT 0,
    created_at        DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_folder_department FOREIGN KEY (department_id)
        REFERENCES department (department_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_folder_folder FOREIGN KEY (parent_folder_id)
        REFERENCES folder (folder_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_folder_app_user FOREIGN KEY (created_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document (
    document_id         INT IDENTITY(1,1) PRIMARY KEY,
    folder_id           INT          NOT NULL,
    created_by          INT          NOT NULL,
    title               VARCHAR(200) NOT NULL,
    description         VARCHAR(MAX) NULL,
    status              VARCHAR(30)  NOT NULL DEFAULT 'Draft',
    current_version_no  INT          NOT NULL DEFAULT 0,
    created_at          DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_document_status CHECK (status IN ('Draft', 'Published', 'Archived')),
    CONSTRAINT fk_document_folder FOREIGN KEY (folder_id)
        REFERENCES folder (folder_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_document_app_user FOREIGN KEY (created_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document_version (
    version_id       INT IDENTITY(1,1) PRIMARY KEY,
    document_id      INT          NOT NULL,
    uploaded_by      INT          NOT NULL,
    version_number   INT          NOT NULL,
    file_name        VARCHAR(255) NOT NULL,
    file_path        VARCHAR(500) NOT NULL,
    file_type        VARCHAR(50)  NOT NULL,
    file_size_bytes  BIGINT       NOT NULL,
    checksum         VARCHAR(64)  NOT NULL,
    change_note      VARCHAR(MAX) NULL,
    created_at       DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_document_version_document_number UNIQUE (document_id, version_number),
    CONSTRAINT fk_document_version_document FOREIGN KEY (document_id)
        REFERENCES document (document_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_document_version_app_user FOREIGN KEY (uploaded_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document_share (
    share_id          INT IDENTITY(1,1) PRIMARY KEY,
    document_id       INT         NOT NULL,
    user_id           INT         NOT NULL,
    permission_level  VARCHAR(20) NOT NULL DEFAULT 'View',
    shared_by         INT         NOT NULL,
    shared_at         DATETIME2   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at        DATETIME2   NULL,
    is_active         BIT         NOT NULL DEFAULT 1,
    CONSTRAINT uq_document_share_document_user UNIQUE (document_id, user_id),
    CONSTRAINT ck_document_share_permission
        CHECK (permission_level IN ('View', 'Comment', 'Edit')),
    CONSTRAINT fk_document_share_document FOREIGN KEY (document_id)
        REFERENCES document (document_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_document_share_user FOREIGN KEY (user_id)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT fk_document_share_shared_by FOREIGN KEY (shared_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document_lock (
    lock_id      INT IDENTITY(1,1) PRIMARY KEY,
    document_id  INT          NOT NULL,
    locked_by    INT          NOT NULL,
    locked_at    DATETIME2    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at   DATETIME2    NULL,
    reason       VARCHAR(255) NULL,
    CONSTRAINT uq_document_lock_document_id UNIQUE (document_id),
    CONSTRAINT fk_document_lock_document FOREIGN KEY (document_id)
        REFERENCES document (document_id) ON DELETE CASCADE ON UPDATE NO ACTION,
    CONSTRAINT fk_document_lock_app_user FOREIGN KEY (locked_by)
        REFERENCES app_user (user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);
