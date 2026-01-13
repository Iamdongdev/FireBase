# Hướng dẫn cấu hình Firebase cho ứng dụng Restaurant App

## Sinh viên: Dương Ngọc Đông - MSV: 1771020158

---

## Bước 1: Tạo Firebase Project

1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** hoặc **"Tạo dự án"**
3. Nhập tên project: `restaurant-1771020158` (chứa mã sinh viên)
4. Có thể bỏ chọn Google Analytics (không bắt buộc)
5. Click **"Create project"**

---

## Bước 2: Thêm ứng dụng Android

1. Trong Firebase Console, click icon Android để thêm app
2. Điền thông tin:
   - **Package name:** `com.example.flutter_app_1771020158`
   - **App nickname:** Restaurant App 1771020158
   - **SHA-1:** (có thể bỏ qua nếu không dùng Google Sign-In)
3. Click **"Register app"**
4. Tải file `google-services.json`
5. Copy file vào thư mục: `android/app/google-services.json`

---

## Bước 3: Cấu hình Android

### File: `android/build.gradle`
Đảm bảo có:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

### File: `android/app/build.gradle`
Đảm bảo có ở cuối file:
```gradle
apply plugin: 'com.google.gms.google-services'
```

Và trong `android` block:
```gradle
android {
    namespace "com.example.flutter_app_1771020158"
    compileSdk 34
    
    defaultConfig {
        applicationId "com.example.flutter_app_1771020158"
        minSdk 21
        targetSdk 34
    }
}
```

---

## Bước 4: Bật Firestore Database

1. Trong Firebase Console, vào **Build > Firestore Database**
2. Click **"Create database"**
3. Chọn **"Start in test mode"** (cho phát triển)
4. Chọn location gần nhất (asia-southeast1 cho Việt Nam)
5. Click **"Enable"**

---

## Bước 5: Cấu hình Security Rules (Test mode)

Trong tab **Rules** của Firestore, sử dụng:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Cho phép đọc/ghi tất cả (chỉ dùng khi phát triển)
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

⚠️ **LƯU Ý:** Rules này chỉ dùng cho mục đích học tập/kiểm tra. 
Trong production cần có rules bảo mật phù hợp.

---

## Bước 6: Cấu hình FlutterFire CLI (Khuyến nghị)

### Cài đặt FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

### Chạy cấu hình tự động:
```bash
flutterfire configure
```

Chọn project Firebase và platforms cần thiết. CLI sẽ tự động tạo file `firebase_options.dart`.

---

## Bước 7: Tạo dữ liệu mẫu

Sau khi cấu hình xong, có thể tạo dữ liệu mẫu bằng cách:

### Cách 1: Gọi trong code
Thêm vào `main.dart` (chỉ chạy 1 lần):
```dart
import 'utils/sample_data.dart';

// Trong initState hoặc sau Firebase.initializeApp()
await SampleData.initSampleData();
```

### Cách 2: Tạo thủ công trong Firebase Console
Tạo 3 collections: `customers`, `menu_items`, `reservations` với cấu trúc theo README.

---

## Bước 8: Chạy ứng dụng

```bash
cd flutter_app_1771020158
flutter pub get
flutter run
```

---

## Cấu trúc Collections cần tạo

### Collection: `customers`
```json
{
  "email": "test@gmail.com",
  "fullName": "Nguyễn Văn A",
  "phoneNumber": "0901234567",
  "address": "123 ABC, TP.HCM",
  "preferences": ["spicy", "seafood"],
  "loyaltyPoints": 100,
  "createdAt": Timestamp,
  "isActive": true
}
```

### Collection: `menu_items`
```json
{
  "name": "Bò lúc lắc",
  "description": "Món bò ngon",
  "category": "Main Course",
  "price": 185000,
  "imageUrl": "https://...",
  "ingredients": ["Bò", "Khoai tây"],
  "isVegetarian": false,
  "isSpicy": false,
  "preparationTime": 25,
  "isAvailable": true,
  "rating": 4.5,
  "createdAt": Timestamp
}
```

### Collection: `reservations`
```json
{
  "customerId": "abc123",
  "reservationDate": Timestamp,
  "numberOfGuests": 4,
  "tableNumber": "A5",
  "status": "pending",
  "specialRequests": "Ghế cho trẻ em",
  "orderItems": [
    {
      "itemId": "xyz789",
      "itemName": "Bò lúc lắc",
      "quantity": 2,
      "price": 185000
    }
  ],
  "subtotal": 370000,
  "serviceCharge": 37000,
  "discount": 0,
  "total": 407000,
  "paymentMethod": null,
  "paymentStatus": "pending",
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

---

## Troubleshooting

### Lỗi: "Firebase has not been initialized"
- Đảm bảo đã gọi `Firebase.initializeApp()` trong main()
- Kiểm tra file `google-services.json` đúng vị trí

### Lỗi: "Permission denied"
- Kiểm tra Firestore Security Rules
- Đảm bảo database ở test mode

### Lỗi: "Package not found"
```bash
flutter clean
flutter pub get
```

---

## Liên hệ hỗ trợ
- **Sinh viên:** Dương Ngọc Đông
- **MSV:** 1771020158
- **Email:** duongngcdong@gmail.com

---
© 2026 - Restaurant App Flutter Firebase
