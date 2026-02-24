DROP DATABASE IF EXISTS secure_db;
CREATE DATABASE secure_db;

USE secure_db;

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

-- ------------------------------------DL MAU-------------------------------------------

INSERT INTO users (email, password, full_name, role) VALUES
-- Pass gốc 123456 (BCrypt)
('admin.user@company.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'Nguyen Van A (Lead)', 'ADMIN'),
('staff.user@company.com', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy', 'Tran Thi B (Staff)', 'USER');


INSERT INTO file_metadata (owner_id, original_file_name, stored_file_name, file_size, iv) VALUES
    (
        1, -- User A upload
        'Hop_dong_lao_dong_2024.pdf',
        'a1b2c3d4-e5f6-7890-1234-56789abcdef0.enc',
        2048576, -- ~2MB
        UNHEX('1A2B3C4D5E6F7A8B9C0D1E2F')
    );

INSERT INTO share_permissions (file_id, shared_with_user_id, permission) VALUES
    (
        1, -- File vừa tạo ở trên
        2, -- Share cho User B
        'VIEW_ONLY'
    );
