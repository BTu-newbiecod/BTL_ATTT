# Secure File System

### Hệ thống lưu trữ file nội bộ với mã hóa đầu cuối (End-to-End Encryption)

---

## Mục lục

[1. Giới thiệu dự án](#1-giới-thiệu-dự-án) <br>
[2. Công nghệ sử dụng](#2-công-nghệ-sử-dụng) <br>
[3. Kiến trúc tổng thể](#3-kiến-trúc-tổng-thể) <br>
[4. Quy tắc](#4-quy-tắc) <br>
[5. Cấu hình Database](#5-cấu-hình-database)

---

## 1. Giới thiệu dự án

### Vấn đề thực tế

Nhân viên thường gửi file nhạy cảm (lương, hợp đồng, tài liệu nội bộ) qua Zalo/Email. <br>
→ Nếu bị hack hoặc lộ thiết bị → **toàn bộ dữ liệu bị đọc được**

---

### Giải pháp

Xây dựng một **Web App nội bộ**:

* File upload sẽ được **mã hóa hoàn toàn**
* Lưu trên server dưới dạng **file rác (.enc)**
* Không ai (kể cả Admin) đọc được trực tiếp từ ổ cứng
* Chỉ user hợp lệ đăng nhập mới xem được

File trên ổ cứng:  **Không đọc được** <br>
File trên web:  **Hiển thị bình thường**

---
## 2. Công nghệ sử dụng

| Công nghệ             | Mục đích              | Mức độ                    |
| --------------------- | --------------------- | ------------------------- |
| **Java 17**           | Ngôn ngữ chính        | OOP, File IO             |
| **Spring Boot**       | Backend framework     | Controller, Service, Repository |
| **Spring Security**   | Auth (Login/Register) | Hiểu config cơ bản        |
| **JPA / Hibernate**   | ORM DB                | Entity + query            |
| **AES (Java Crypto)** | Mã hóa file           | Quan trọng                |
| **Apache PDFBox**     | Convert PDF → Image   | Biết dùng                 |
| **Tailwind CSS**      | UI                    | Cơ bản                    |

---

## 3. Kiến trúc tổng thể

### Luồng dữ liệu

#### 1. Upload

**Browser → Controller → Service → Storage**

##### Service xử lý:

**Bước 1: Tạo IV**

* Random 12 bytes
* Đảm bảo cùng file → mã hóa ra khác nhau

---

**Bước 2: Tạo Key (KHÔNG lưu DB)**

```text
Key = HMAC_SHA256(MasterKey + UserID + FileName)
```

* MasterKey: lưu trong `application.properties`
* Không lưu Key vào DB

---

**Bước 3: Mã hóa**

* Thuật toán: `AES/GCM/NoPadding`
* Output: `.enc`

---

#### 2. Lưu trữ

* File → `C:/uploads`
* DB lưu:

    * file name
    * owner
    * IV

KHÔNG lưu Key

---

#### 3. Xem file

**Flow:**

1. Lấy IV + metadata từ DB
2. Tính lại Key
3. Giải mã file `.enc`
4. Convert PDF → Image
5. Add watermark
6. Trả về browser

---

## UI Design

https://app.uizard.io/p/c376780b

---

## 4. Quy tắc

### Git Flow

* `main`: code stable →  không push trực tiếp
* Tạo branch:

```bash
feature/[module]-[feature]
```

Ví dụ:

```bash
feature/auth-login
feature/core-encryption
```

---

### Clean Code

* Class: `PascalCase`
* Variable: `camelCase`

---

### Code to Interface

* Controller gọi Impl
* Controller gọi Interface

---

### DTO Rule

* Không trả Entity
* Luôn dùng DTO

---

## 5. Cấu hình Database

Spring Boot hỗ trợ tự động chạy file:

* `schema.sql` → tạo bảng
* `data.sql` → insert dữ liệu mẫu <br>
  (có thể tự insert thủ công vào MySQL)
---

### Cấu hình trong `application.properties`

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/secure_db
spring.datasource.username=root
spring.datasource.password=your_password

spring.jpa.hibernate.ddl-auto=none
spring.sql.init.mode=always
spring.jpa.defer-datasource-initialization=true
```

---
## Nguyên tắc thiết kế
* SOLID
* Clean Architecture
* Maintainable
* Security-first

---

## Ghi chú cuối

* Không bao giờ lưu Encryption Key vào DB
* Luôn validate quyền trước khi trả file
* Giải mã file chỉ trong RAM (không ghi ra disk)

---