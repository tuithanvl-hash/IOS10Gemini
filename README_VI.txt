GEMINI GLASS - iOS 10 source project
=====================================

Target: iPad 4 / iOS 10.3.4 (32-bit ARMv7s)
Language: Objective-C / UIKit
Deployment target: iOS 10.0

TÍNH NĂNG
- Giao diện blur/translucent kiểu Liquid Glass, bo góc
- Nhập Gemini API Key ngay trong ứng dụng
- Gửi tin nhắn qua HTTPS tới Gemini
- Lưu lịch sử chat trên thiết bị
- Chat mới, model có thể chỉnh sửa
- Hỗ trợ xoay ngang/dọc

LƯU Ý QUAN TRỌNG
Đây là mã nguồn dự án Xcode, CHƯA PHẢI IPA đã ký.
Muốn tạo IPA cài được cần macOS + Xcode có iOS SDK phù hợp,
chứng chỉ/provisioning profile hoặc phương thức sideload phù hợp.
Không thể ký IPA hợp lệ từ môi trường hiện tại.

CÁCH BUILD
1. Giải nén ZIP trên Mac.
2. Mở GeminiGlass.xcodeproj bằng Xcode.
3. Chọn iPad 4 hoặc Generic iOS Device.
4. Chọn Team trong Signing & Capabilities.
5. Build/Archive. Nếu Xcode mới loại bỏ armv7s, cần Xcode/SDK cũ
   còn hỗ trợ armv7s và iOS 10.
6. Export IPA và sideload bằng công cụ tương thích.

GEMINI API
- Model mặc định: gemini-2.5-flash
- Endpoint generateContent (legacy nhưng vẫn được hỗ trợ).
- Có thể đổi model trong ô Model nếu model đó được API key của bạn hỗ trợ.
- Tạo API key tại https://aistudio.google.com/apikey

BẢO MẬT
API key được lưu trong NSUserDefaults để tiện dùng trên máy cá nhân.
Không chia sẻ bản cài có API key của bạn. Với app phát hành rộng rãi,
nên dùng máy chủ trung gian thay vì nhúng API key trong ứng dụng.
