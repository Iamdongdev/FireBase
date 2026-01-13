# Restaurant App - Flutter Firebase

## Thông tin sinh viên
- **Họ và tên:** Dương Ngọc Đông
- **Mã sinh viên:** 1771020158
- **Ngày sinh:** 20/06/2005
- **Môn học:** Lập trình Mobile
- **Đề số:** 05 - Flutter Firebase

## Mô tả dự án
Ứng dụng quản lý nhà hàng với Firebase Firestore, cho phép:
- Khách hàng đăng ký/đăng nhập
- Xem menu món ăn (real-time)
- Đặt bàn và đặt món
- Thanh toán và tích lũy điểm thưởng
- Quản lý đặt bàn của khách hàng

## Cấu trúc dự án

```
lib/
├── main.dart                    # Entry point
├── models/                      # Data models
│   ├── customer_model.dart
│   ├── menu_item_model.dart
│   ├── reservation_model.dart
│   └── models.dart
├── services/                    # Firebase service
│   ├── firebase_service.dart
│   └── services.dart
├── repositories/                # Repository pattern - CRUD
│   ├── customer_repository.dart
│   ├── menu_item_repository.dart
│   ├── reservation_repository.dart
│   └── repositories.dart
├── screens/                     # UI screens
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart
│   ├── menu_screen.dart
│   ├── menu_item_detail_screen.dart
│   ├── create_reservation_screen.dart
│   ├── my_reservations_screen.dart
│   ├── reservation_detail_screen.dart
│   └── screens.dart
└── utils/
    └── sample_data.dart         # Dữ liệu mẫu
```

## Cơ sở dữ liệu Firestore

### Collection: customers
- `customerId` (Document ID)
- `email` (String)
- `fullName` (String)
- `phoneNumber` (String)
- `address` (String)
- `preferences` (Array of Strings)
- `loyaltyPoints` (Integer)
- `createdAt` (Timestamp)
- `isActive` (Boolean)

### Collection: menu_items
- `itemId` (Document ID)
- `name` (String)
- `description` (String)
- `category` (String: "Appetizer", "Main Course", "Dessert", "Beverage", "Soup")
- `price` (Double)
- `imageUrl` (String)
- `ingredients` (Array of Strings)
- `isVegetarian` (Boolean)
- `isSpicy` (Boolean)
- `preparationTime` (Integer)
- `isAvailable` (Boolean)
- `rating` (Double: 0.0 - 5.0)
- `createdAt` (Timestamp)

### Collection: reservations
- `reservationId` (Document ID)
- `customerId` (String - reference)
- `reservationDate` (Timestamp)
- `numberOfGuests` (Integer)
- `tableNumber` (String, nullable)
- `status` (String: "pending", "confirmed", "seated", "completed", "cancelled", "no_show")
- `specialRequests` (String, nullable)
- `orderItems` (Array of Maps)
- `subtotal` (Double)
- `serviceCharge` (Double)
- `discount` (Double)
- `total` (Double)
- `paymentMethod` (String, nullable: "cash", "card", "online")
- `paymentStatus` (String: "pending", "paid", "refunded")
- `createdAt` (Timestamp)
- `updatedAt` (Timestamp)

## Chức năng chính

### 1. Đăng ký/Đăng nhập (5 điểm)
- Form đăng ký: email, fullName, phoneNumber, address
- Multi-select cho preferences (sở thích ăn uống)
- Đăng nhập bằng email

### 2. Menu (8 điểm)
- Hiển thị danh sách món ăn với StreamBuilder (real-time)
- GridView với hình ảnh, tên, giá, rating
- Badge "Hết món" nếu !isAvailable
- Icon cho vegetarian (🥬), spicy (🌶️)
- Tìm kiếm trong name, description, ingredients
- Lọc theo category, vegetarian, spicy

### 3. Đặt bàn (7 điểm)
- DatePicker, TimePicker
- Number picker cho số khách
- TextField cho yêu cầu đặc biệt
- Thêm món với tăng/giảm số lượng
- Tính subtotal, serviceCharge (10%), total

### 4. Đặt bàn của tôi (5 điểm)
- Danh sách đặt bàn real-time
- Màu sắc theo status
- Chi tiết đầy đủ
- Thanh toán với loyalty points

### 5. Thanh toán
- Sử dụng loyaltyPoints (1 point = 1000đ, tối đa 50% total)
- Cộng loyaltyPoints mới (1% total)
- Trừ loyaltyPoints đã dùng
- Chọn phương thức: cash, card, online

## Cài đặt và chạy

### Yêu cầu
- Flutter SDK >= 3.0
- Dart SDK >= 3.0
- Firebase project đã cấu hình

### Bước 1: Cài đặt dependencies
```bash
flutter pub get
```

### Bước 2: Cấu hình Firebase
1. Tạo project Firebase mới (nên đặt tên chứa MSV: restaurant-1771020158)
2. Thêm ứng dụng Android với package name: `com.example.flutter_app_1771020158`
3. Tải file `google-services.json` và đặt vào `android/app/`
4. Bật Firestore Database trong Firebase Console

### Bước 3: Chạy ứng dụng
```bash
flutter run
```

### Bước 4: Tạo dữ liệu mẫu (optional)
Gọi hàm `SampleData.initSampleData()` một lần để tạo dữ liệu mẫu.

## Packages sử dụng
```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^latest
  cloud_firestore: ^latest
  shared_preferences: ^latest
  intl: ^latest
```

## Screenshots

### Màn hình chính
- AppBar hiển thị: "Restaurant App - 1771020158"
- Bottom Navigation: Menu, Đặt bàn, Đặt bàn của tôi

### Màn hình Menu
- GridView hiển thị món ăn
- Tìm kiếm và lọc
- Badge hết món, icon chay/cay

### Màn hình Đặt bàn
- Form chọn ngày, giờ, số khách
- Danh sách món đã đặt
- Tổng tiền realtime

### Màn hình Thanh toán
- Hiển thị loyalty points
- Tính giảm giá tự động
- Chọn phương thức thanh toán

## Dữ liệu mẫu
- 5 customers mẫu
- 20 menu_items mẫu (phân bổ các category)
- 10 reservations mẫu (nhiều trạng thái khác nhau)

## Liên hệ
- Email: duongngcdong@gmail.com
- MSV: 1771020158

---
© 2026 Dương Ngọc Đông - Restaurant App Flutter Firebase
