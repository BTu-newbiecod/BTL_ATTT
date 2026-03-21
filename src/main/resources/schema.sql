CREATE TABLE users (
                       id BIGINT NOT NULL AUTO_INCREMENT,
                       email VARCHAR(255) NOT NULL,
                       password VARCHAR(255) NOT NULL,
                       full_name VARCHAR(100) NOT NULL,
                       role VARCHAR(20) NOT NULL DEFAULT 'USER', -- (ADMIN, USER)
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

                       PRIMARY KEY (id),
                       UNIQUE KEY uk_users_email (email) -- Email phải là duy nhất để login
);


CREATE TABLE file_metadata (
                               id BIGINT NOT NULL AUTO_INCREMENT,
                               owner_id BIGINT NOT NULL,
                               original_file_name VARCHAR(255) NOT NULL, --  (VD: Hop-dong.pdf)
                               stored_file_name VARCHAR(255) NOT NULL,   -- Tên file trên đĩa (VD: uuid.enc)
                               file_size BIGINT NOT NULL,                -- Kích thước file (bytes)
                               content_type VARCHAR(100) DEFAULT 'application/pdf',
                               iv BINARY(12) NOT NULL,
                               created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                               PRIMARY KEY (id),
                               INDEX idx_file_owner (owner_id),

                               CONSTRAINT fk_file_owner
                                   FOREIGN KEY (owner_id) REFERENCES users(id)
                                       ON DELETE CASCADE -- Xóa user thì xóa luôn metadata file
);


CREATE TABLE share_permissions (
                                   id BIGINT NOT NULL AUTO_INCREMENT,
                                   file_id BIGINT NOT NULL,
                                   shared_with_user_id BIGINT NOT NULL,
                                   permission VARCHAR(20) NOT NULL DEFAULT 'VIEW_ONLY',
                                   created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                                   PRIMARY KEY (id),

                                   INDEX idx_share_user (shared_with_user_id),

    --  1 file chỉ share cho 1 người 1 lần
                                   UNIQUE KEY uk_file_user_share (file_id, shared_with_user_id),

                                   CONSTRAINT fk_share_file
                                       FOREIGN KEY (file_id) REFERENCES file_metadata(id)
                                           ON DELETE CASCADE, -- Xóa file thì xóa luôn quyền share

                                   CONSTRAINT fk_share_user
                                       FOREIGN KEY (shared_with_user_id) REFERENCES users(id)
                                           ON DELETE CASCADE
);