# Smart Socket IoT System

Hệ thống quản lý và giám sát điện năng tiêu thụ cho ổ cắm thông minh.

##  Công nghệ sử dụng
* **Hardware:** ESP32, Cảm biến ACS712, Relay.
* **Backend:** Java Spring Boot, SQLite.
* **Mobile App:** Flutter (Dart).
* **DevOps:** Docker, Docker Compose.
* **Giao thức:** MQTT, HTTP.

## Tính năng chính
1. Điều khiển bật/tắt thiết bị điện từ xa qua ứng dụng di động.
2. Giám sát cường độ dòng điện và công suất tiêu thụ thời gian thực.
3. Tự động ngắt điện khi phát hiện quá tải để đảm bảo an toàn.
4. Triển khai nhanh chóng toàn bộ hệ thống Server qua Docker.

## Cấu trúc dự án
* `/hardware`: Mã nguồn C++ cho ESP32.
* `/backend`: Mã nguồn Spring Boot.
* `/mobile_app`: Mã nguồn Flutter.
* `/docker`: File cấu hình triển khai.
