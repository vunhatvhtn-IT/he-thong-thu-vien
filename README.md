# Hệ thống quản lý thư viện Trường ĐH Công Thương (HUIT Library Management System)

[![CI](https://github.com/vunhatvhtn-IT/he-thong-thu-vien/actions/workflows/ci.yml/badge.svg)](https://github.com/vunhatvhtn-IT/he-thong-thu-vien/actions/workflows/ci.yml)

Hệ thống quản lý thư viện toàn diện cho trường đại học, bao gồm **website bạn đọc & quản trị**, **ứng dụng di động** và **chatbot tiếng Việt**, kết nối đồng bộ qua một **REST API (Node.js + TypeScript)** và cơ sở dữ liệu **SQL Server**. Dự án hỗ trợ đầy đủ nghiệp vụ mượn/trả bằng mã vạch, đặt phòng học nhóm theo ca, bán giáo trình/tài liệu và tra cứu thông minh.

| Trang chủ bạn đọc | Lập phiếu mượn (thủ thư) |
|---|---|
| ![Trang chủ bạn đọc](docs/images/web-ban-doc.png) | ![Lập phiếu mượn](docs/images/web-lap-phieu.png) |
| **Báo cáo thống kê** | **Ứng dụng di động (React Native)** |
| ![Báo cáo thống kê](docs/images/web-bao-cao.png) | <img src="docs/images/app-tra-cuu.jpg" width="180"> <img src="docs/images/app-sach-cua-toi.jpg" width="180"> |

---

## Kiến trúc hệ thống

```text
Web (React + Vite) ──────┐
                         ├── HTTP/REST ──> Backend API (Express + TypeScript) ── Prisma ──> SQL Server 2022
Mobile (React Native) ───┘                         │
                                                   └── REST ──> Rasa NLU (5005) ──> Action Server (5055) ──> Backend API
```

### Cấu trúc thư mục

| Thư mục / Tệp | Vai trò |
|---|---|
| `web/` | Ứng dụng Web (React + Ant Design) dành cho **Bạn đọc** và **Thủ thư / Quản trị** (`/admin`) |
| `mobile/` | Ứng dụng di động đa nền tảng (React Native + Expo Router) cho bạn đọc |
| `backend/` | REST API (Express + TypeScript + Prisma), xử lý nghiệp vụ, phân quyền JWT, email nhắc hạn & unit test |
| `chatbot/` | Chatbot tiếng Việt sử dụng Rasa 3.6 (dữ liệu huấn luyện NLU/Stories/Rules và Custom Actions) |
| `database/` | Script SQL (`schema.sql`) và tài liệu mô tả 23 bảng CSDL chuẩn 3NF |
| `deploy/` | Cấu hình `Caddyfile` phục vụ reverse proxy và tự động cấp chứng chỉ HTTPS khi triển khai |
| `docs/` | Tài liệu kỹ thuật: danh sách API, sơ đồ ERD, Use Case, hướng dẫn cài đặt Windows/macOS, đối chiếu yêu cầu |
| `scripts/` | Script hỗ trợ khởi chạy và kiểm tra môi trường phát triển (`dev.ps1`, `ensure-sql.ps1`, `kiem-tra-mac.sh`) |
| `docker-compose.yml` | Khởi chạy nhanh SQL Server 2022 bằng Docker cho môi trường phát triển |
| `docker-compose.prod.yml` | Triển khai đồng bộ toàn bộ hệ thống (DB, Backend, Rasa, Actions, Web + Caddy) |

---

## Chức năng chính

### 1. Web Bạn đọc & Quản trị (`web/`)
- **Phân hệ Bạn đọc:** Tra cứu đầu sách, đặt mượn trực tuyến, gia hạn sách, xem lịch sử mượn trả, đặt phòng học nhóm theo ca, đặt mua giáo trình/tài liệu và trò chuyện với chatbot tích hợp.
- **Phân hệ Thủ thư:** Lập phiếu mượn và trả sách bằng mã vạch (máy quét hoặc webcam), quản lý kho sách & bản sao, nhập sách và thanh lý, cấp/khóa thẻ thư viện, xử lý vi phạm, kiểm tra tình trạng phòng khi trả phòng, xử lý đơn đặt tài liệu.
- **Phân hệ Quản trị:** Quản lý tài khoản, nhân viên, cấu hình tham số quy định nghiệp vụ (số ngày mượn, tiền phạt, giờ mở cửa...), xem biểu đồ báo cáo thống kê (Recharts), xuất báo cáo Excel (`xlsx`) và theo dõi nhật ký thao tác (Audit Log).

### 2. Ứng dụng di động (`mobile/`)
- Đăng nhập, đăng ký và quản lý thông tin tài khoản bạn đọc (`expo-secure-store`).
- Tra cứu danh mục sách, xem chi tiết đầu sách và quét mã vạch bằng camera (`expo-camera`).
- Theo dõi phiếu mượn hiện tại, gia hạn sách trực tuyến.
- Đặt phòng học nhóm theo ca, mua giáo trình/tài liệu và hỏi đáp với chatbot.

### 3. Backend API (`backend/`)
- **Bảo mật & Phân quyền:** Xác thực JWT, phân quyền 3 vai trò (`ADMIN`, `LIBRARIAN`, `READER`), kiểm tra dữ liệu đầu vào bằng `Zod` và ghi nhật ký thay đổi dữ liệu (`AuditLog`).
- **Toàn vẹn dữ liệu:** Các nghiệp vụ mượn/trả, nhập/thanh lý sách và đặt hàng chạy trong `prisma.$transaction`; trừ tồn kho bằng cập nhật có điều kiện (`stock >= số lượng`) để tránh bán vượt tồn kho khi đặt đồng thời.
- **Nghiệp vụ chuyên biệt:** Kiểm tra trùng lịch và sức chứa phòng theo ca (`rooms.service.ts`), tác vụ nền gửi email nhắc hạn trả mỗi sáng qua `Nodemailer` (chống gửi trùng trong ngày qua `NotificationLog`).
- **Kiểm thử:** Tách các quy tắc nghiệp vụ cốt lõi (tiền phạt, gia hạn, điều kiện mượn, hạn thẻ, ca phòng, hoa hồng) thành hàm thuần trong `rules/rules.ts`, kiểm thử bằng **37 unit test Vitest** và chạy tự động trên GitHub Actions.

### 4. Chatbot tiếng Việt (`chatbot/`)
- Hiểu ý định (NLU) tiếng Việt với Rasa 3.6 và kết nối trực tiếp Backend API qua Custom Actions (xác thực bằng `INTERNAL_API_KEY`).
- Hỗ trợ tra cứu sách theo tên hoặc chuyên ngành, gợi ý sách, kiểm tra phòng học trống, xem danh sách sách đang mượn/lịch đặt phòng cá nhân, giải đáp quy định mượn trả, tiền phạt, thẻ thư viện, giờ mở cửa và mua tài liệu.

---

## Công nghệ sử dụng

| Thành phần | Công nghệ chính |
|---|---|
| **Backend** | Node.js 22, Express 4, TypeScript 5.6, Prisma 5, Zod 4, JWT, bcryptjs, Nodemailer, Vitest |
| **Cơ sở dữ liệu** | SQL Server 2022 (23 bảng chuẩn 3NF, quản lý migration qua Prisma Migrate) |
| **Web Frontend** | React 18, Vite 5, TypeScript 5.6, Ant Design 5, React Router 6, Axios, Recharts, SheetJS (`xlsx`) |
| **Mobile App** | React Native 0.88, Expo SDK 58 (Expo Router, Expo Camera, Expo Secure Store) |
| **Chatbot** | Rasa 3.6.20, Rasa SDK 3.6.2 (Python 3.10) |
| **Triển khai & CI** | Docker, Docker Compose, Caddy (HTTPS), GitHub Actions |

---

## Hướng dẫn cài đặt & chạy nhanh

> **Yêu cầu môi trường:** Node.js 22 LTS, Docker (hoặc SQL Server 2019/2022), Python 3.10 (nếu chạy Chatbot cục bộ). Xem hướng dẫn chi tiết cho Windows và macOS tại [docs/cai-dat.md](docs/cai-dat.md) và [docs/cai-dat-macos.md](docs/cai-dat-macos.md).

### 1. Lưu ý cấu hình biến môi trường (`.env`)
- Các thư mục `backend/`, `web/`, `mobile/`, `chatbot/` đều có sẵn file `.env.example`. Hãy sao chép thành `.env` trước khi chạy (`cp .env.example .env` trên macOS/Linux hoặc `copy .env.example .env` trên Windows).
- Khóa `INTERNAL_API_KEY` trong `backend/.env` và `chatbot/.env` phải giống nhau để Action Server giao tiếp được với Backend.
- Khi triển khai bằng `docker-compose.prod.yml`, sao chép `.env.prod.example` ở thư mục gốc thành `.env.prod` và điền đầy đủ thông tin tên miền, mật khẩu DB, JWT secret.

### 2. Khởi chạy CSDL & Backend (`http://localhost:5000`)
```bash
# Khởi chạy SQL Server 2022 bằng Docker (cổng 1433)
docker compose up -d

# Cài đặt và khởi tạo CSDL cho Backend
cd backend
cp .env.example .env
npm install
npm run db:migrate
npm run db:seed
npm run dev          # Kiểm tra tại: http://localhost:5000/api/health
```

### 3. Khởi chạy Web (`http://localhost:5173`)
```bash
cd web
cp .env.example .env
npm install
npm run dev          # Trang bạn đọc: http://localhost:5173 | Trang quản trị: /admin
```

### 4. Khởi chạy Mobile App (Expo)
```bash
cd mobile
cp .env.example .env
npm install
npm start            # Quét QR bằng ứng dụng Expo Go trên điện thoại
```

### 5. Khởi chạy Chatbot (tùy chọn, cổng `5005` & `5055`)
Có thể chạy nhanh bằng Docker Compose riêng của chatbot (không cần cài Python 3.10 trên máy):
```bash
cd chatbot
cp .env.example .env
docker compose -f docker-compose.rasa.yml run --rm rasa train
docker compose -f docker-compose.rasa.yml up -d
```

### Tài khoản mẫu & Kiểm thử
- **Tài khoản demo:** `admin / Admin@123` (Quản trị) · `thuthu / Thuthu@123` (Thủ thư) · `sinhvien / Sinhvien@123` (Bạn đọc)
- **Chạy Unit Test:** `cd backend && npm test`

---

## Tài liệu tham khảo

- [Hướng dẫn cài đặt chi tiết](docs/cai-dat.md) · [Hướng dẫn trên macOS](docs/cai-dat-macos.md)
- [Danh sách API](docs/api.md) · [Sơ đồ ERD](docs/erd.md) · [Đối chiếu yêu cầu đề tài](docs/doi-chieu-yeu-cau.md)
- [Lịch sử thay đổi (CHANGELOG)](CHANGELOG.md)

## Nhóm thực hiện

* **Nguyễn Hải Đăng (Nhóm trưởng):** Triển khai CSDL, xây dựng Backend API, quy tắc nghiệp vụ, kiểm thử API/Backend và tích hợp Chatbot với API.
* **Vũ Hồ Trọng Nhật** ([GitHub](https://github.com/vunhatvhtn-IT)): Phân tích & thiết kế hệ thống (Use-Case, ERD chuẩn 3NF), phát triển Website quản trị/bạn đọc và Mobile App (React Native), tích hợp RESTful API và xác thực JWT; thực hiện kiểm thử chức năng (Functional Testing), giao diện và phân quyền trên Web & Mobile theo bộ Test Case đã thiết kế.
* **Nguyễn Huỳnh Trúc Lam:** Xây dựng và huấn luyện Chatbot Rasa.
