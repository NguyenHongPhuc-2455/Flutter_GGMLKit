# UniScan - Setup Guide

## 📱 Hoàn thiện ứng dụng

### 1. Copy Logo vào project

**Bước 1:** Copy file logo
```
Nguồn: d:\Work-space\Flutter\UniScan\Dự án\Hình ảnh dự án\LOGO_APP-removebg-preview.png
Đích: d:\Work-space\Flutter\UniScan\uniscan_app\assets\images\logo.png
```

**Bước 2:** Tạo thư mục nếu chưa có
```bash
mkdir assets
mkdir assets\images
```

**Bước 3:** Copy file (dùng File Explorer hoặc command)
```bash
copy "d:\Work-space\Flutter\UniScan\Dự án\Hình ảnh dự án\LOGO_APP-removebg-preview.png" "assets\images\logo.png"
```

### 2. Tạo App Icon từ Logo

```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

Lệnh này sẽ tự động tạo icon cho Android và iOS từ logo.

### 3. Chạy ứng dụng

```bash
flutter run
```

## 🎯 Tính năng Auto-Download Models

### Lần đầu mở app:
1. ✅ Hiển thị Splash Screen
2. ✅ Tự động tải 2 models quan trọng:
   - 🇬🇧 English (~25 MB)
   - 🇻🇳 Vietnamese (~28 MB)
3. ✅ Hiển thị progress bar
4. ✅ Sau khi xong → Vào Home Page

### Lần sau mở app:
- ⚡ Vào thẳng Home Page (không download lại)
- ✅ Dùng offline hoàn toàn

### Download thêm ngôn ngữ:
1. Vào **Settings**
2. Scroll xuống **Translation Models**
3. Chọn ngôn ngữ cần dùng
4. Tap **Download**

## 📋 Danh sách 15 ngôn ngữ hỗ trợ:

- 🇬🇧 English
- 🇻🇳 Vietnamese
- 🇨🇳 Chinese
- 🇯🇵 Japanese
- 🇰🇷 Korean
- 🇪🇸 Spanish
- 🇫🇷 French
- 🇩🇪 German
- 🇮🇹 Italian
- 🇵🇹 Portuguese
- 🇷🇺 Russian
- 🇸🇦 Arabic
- 🇮🇳 Hindi
- 🇹🇭 Thai
- 🇮🇩 Indonesian

## ⚠️ Lưu ý quan trọng

### Tại sao không bundle models sẵn?
- ❌ Google ML Kit không cho phép
- ❌ Kích thước quá lớn (15 models × 25MB = ~400MB)
- ❌ Google Play/App Store giới hạn APK size
- ❌ Vi phạm bản quyền Google

### Giải pháp tốt nhất:
- ✅ Auto-download English + Vietnamese lần đầu
- ✅ User download thêm ngôn ngữ khác khi cần
- ✅ Dùng offline mãi mãi sau khi download
- ✅ Tiết kiệm dung lượng app

## 🚀 Build Release APK

```bash
flutter build apk --release
```

APK sẽ ở: `build/app/outputs/flutter-apk/app-release.apk`

## 📱 Cài đặt trên thiết bị

```bash
flutter install
```

hoặc copy APK vào điện thoại và cài đặt thủ công.

## 🎨 Giao diện mới

- ✅ Logo UniScan ở header
- ✅ Card lớn "Scan Document" với gradient
- ✅ Grid 2x2 các tính năng
- ✅ Privacy info
- ✅ App icon custom

## 🔧 Troubleshooting

### Nếu logo không hiển thị:
1. Kiểm tra file tồn tại: `assets/images/logo.png`
2. Chạy: `flutter clean && flutter pub get`
3. Restart app

### Nếu download models lỗi:
1. Kiểm tra kết nối internet
2. Thử download từng ngôn ngữ trong Settings
3. Xem logs: `flutter run --verbose`

## ✨ Hoàn tất!

App UniScan đã sẵn sàng với:
- 📸 OCR Text Recognition
- 🌐 Offline Translation (15 ngôn ngữ)
- 📄 PDF Generation
- 🕐 Translation History
- ✋ Hand Gesture (Demo)
- 🔒 100% Privacy Protected
