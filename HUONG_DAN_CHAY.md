# 🚀 UniScan - Hướng dẫn chạy dự án

## 📋 Các bước thực hiện

### Bước 1: Di chuyển vào thư mục dự án
```bash
cd d:\Work-space\Flutter\UniScan\uniscan_app
```

### Bước 2: Cài đặt dependencies
```bash
flutter pub get
```

**Lưu ý:** Lệnh này sẽ tải về tất cả các package cần thiết. Có thể mất vài phút.

### Bước 3: Kiểm tra thiết bị
```bash
flutter devices
```

**Kết quả mong đợi:** Bạn sẽ thấy danh sách các thiết bị/emulator có sẵn.

### Bước 4: Chạy ứng dụng (Debug mode)
```bash
flutter run
```

**Hoặc chạy trên thiết bị cụ thể:**
```bash
flutter run -d <device_id>
```

### Bước 5: Build APK (Release mode)
```bash
flutter build apk --release
```

**File APK sẽ được tạo tại:**
```
d:\Work-space\Flutter\UniScan\uniscan_app\build\app\outputs\flutter-apk\app-release.apk
```

## 🔧 Các lệnh hữu ích khác

### Kiểm tra lỗi code
```bash
flutter analyze
```

### Format code
```bash
flutter format .
```

### Clean build
```bash
flutter clean
flutter pub get
```

### Build APK split theo ABI (giảm kích thước)
```bash
flutter build apk --split-per-abi
```

### Chạy ở chế độ profile (để test performance)
```bash
flutter run --profile
```

## ⚠️ Lưu ý quan trọng

### 1. Lần chạy đầu tiên
- App sẽ tải các AI models (~100MB) khi sử dụng lần đầu
- Cần kết nối internet cho lần đầu
- Sau đó hoạt động 100% offline

### 2. Permissions
- App sẽ yêu cầu quyền Camera, Storage khi chạy lần đầu
- Cần chấp nhận để sử dụng đầy đủ tính năng

### 3. Yêu cầu hệ thống
- Android 5.0 (API 21) trở lên
- Tối thiểu 2GB RAM
- 200MB dung lượng trống

## 🐛 Xử lý lỗi thường gặp

### Lỗi: "No devices found"
**Giải pháp:**
1. Bật USB Debugging trên điện thoại
2. Hoặc khởi động Android Emulator
3. Chạy lại `flutter devices`

### Lỗi: "Gradle build failed"
**Giải pháp:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Lỗi: "Version conflict"
**Giải pháp:**
```bash
flutter pub upgrade
```

## 📱 Test trên thiết bị thật

1. Bật **Developer Options** trên điện thoại
2. Bật **USB Debugging**
3. Kết nối điện thoại với máy tính
4. Chạy `flutter devices` để kiểm tra
5. Chạy `flutter run`

## 🎯 Các tính năng đã implement

✅ OCR - Nhận dạng văn bản từ ảnh
✅ Translation - Dịch thuật offline
✅ PDF Generation - Tạo PDF từ ảnh
✅ Translation History - Lịch sử dịch thuật
✅ PDF Management - Quản lý PDF

## 🔜 Tính năng đang phát triển

⏳ Hand Gesture Control
⏳ Speech-to-Text
⏳ Text-to-Speech
⏳ PDF Viewer
⏳ Share functionality

---

**Chúc bạn code vui vẻ! 🎉**
