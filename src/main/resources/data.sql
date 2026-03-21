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