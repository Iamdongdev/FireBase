import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

/// Script để tạo dữ liệu mẫu cho ứng dụng
/// Chạy hàm initSampleData() một lần để khởi tạo dữ liệu
class SampleData {
  static Future<void> initSampleData() async {
    await _createSampleCustomers();
    await _createSampleMenuItems();
    await _createSampleReservations();
    print('=== ĐÃ TẠO DỮ LIỆU MẪU THÀNH CÔNG ===');
  }

  // Tạo 5 customers mẫu
  static Future<void> _createSampleCustomers() async {
    final customers = [
      {
        'email': 'duongngcdong@gmail.com',
        'fullName': 'Dương Ngọc Đông',
        'phoneNumber': '0901234567',
        'address': '123 Nguyễn Huệ, Q.1, TP.HCM',
        'preferences': ['spicy', 'seafood', 'grilled'],
        'loyaltyPoints': 150,
        'createdAt': Timestamp.now(),
        'isActive': true,
      },
      {
        'email': 'nguyenvana@gmail.com',
        'fullName': 'Nguyễn Văn A',
        'phoneNumber': '0902345678',
        'address': '456 Lê Lợi, Q.1, TP.HCM',
        'preferences': ['vegetarian', 'soup'],
        'loyaltyPoints': 80,
        'createdAt': Timestamp.now(),
        'isActive': true,
      },
      {
        'email': 'tranthib@gmail.com',
        'fullName': 'Trần Thị B',
        'phoneNumber': '0903456789',
        'address': '789 Hai Bà Trưng, Q.3, TP.HCM',
        'preferences': ['sweet', 'noodles'],
        'loyaltyPoints': 200,
        'createdAt': Timestamp.now(),
        'isActive': true,
      },
      {
        'email': 'levanc@gmail.com',
        'fullName': 'Lê Văn C',
        'phoneNumber': '0904567890',
        'address': '321 Võ Văn Tần, Q.3, TP.HCM',
        'preferences': ['spicy', 'grilled', 'noodles'],
        'loyaltyPoints': 50,
        'createdAt': Timestamp.now(),
        'isActive': true,
      },
      {
        'email': 'phamthid@gmail.com',
        'fullName': 'Phạm Thị D',
        'phoneNumber': '0905678901',
        'address': '654 CMT8, Q.10, TP.HCM',
        'preferences': ['seafood', 'soup', 'sweet'],
        'loyaltyPoints': 120,
        'createdAt': Timestamp.now(),
        'isActive': true,
      },
    ];

    for (var customer in customers) {
      await FirebaseService.customersCollection.add(customer);
    }
    print('Đã tạo ${customers.length} customers mẫu');
  }

  // Tạo 20 menu items mẫu
  static Future<void> _createSampleMenuItems() async {
    final menuItems = [
      // Appetizer (4 món)
      {
        'name': 'Gỏi cuốn tôm thịt',
        'description': 'Gỏi cuốn truyền thống với tôm, thịt heo, rau sống và bún tươi',
        'category': 'Appetizer',
        'price': 45000,
        'imageUrl': 'https://images.unsplash.com/photo-1562967916-eb82221dfb44?w=400',
        'ingredients': ['Tôm', 'Thịt heo', 'Bún', 'Rau sống', 'Bánh tráng'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 10,
        'isAvailable': true,
        'rating': 4.5,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Chả giò hải sản',
        'description': 'Chả giò giòn rụm với nhân hải sản tươi ngon',
        'category': 'Appetizer',
        'price': 55000,
        'imageUrl': 'https://images.unsplash.com/photo-1544025162-d76694265947?w=400',
        'ingredients': ['Tôm', 'Cua', 'Mực', 'Bánh tráng', 'Rau thơm'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 15,
        'isAvailable': true,
        'rating': 4.3,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Salad rau củ chay',
        'description': 'Salad tươi mát với các loại rau củ theo mùa và sốt dầu giấm',
        'category': 'Appetizer',
        'price': 35000,
        'imageUrl': 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
        'ingredients': ['Xà lách', 'Cà chua', 'Dưa leo', 'Cà rốt', 'Sốt dầu giấm'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 8,
        'isAvailable': true,
        'rating': 4.0,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Nem nướng Nha Trang',
        'description': 'Nem nướng đặc sản Nha Trang, ăn kèm rau sống và bánh tráng',
        'category': 'Appetizer',
        'price': 65000,
        'imageUrl': 'https://images.unsplash.com/photo-1529692236671-f1f6cf9683ba?w=400',
        'ingredients': ['Thịt heo', 'Gia vị đặc biệt', 'Rau sống', 'Bánh tráng'],
        'isVegetarian': false,
        'isSpicy': true,
        'preparationTime': 20,
        'isAvailable': true,
        'rating': 4.7,
        'createdAt': Timestamp.now(),
      },

      // Main Course (6 món)
      {
        'name': 'Bò lúc lắc',
        'description': 'Thịt bò Úc áp chảo với khoai tây chiên và rau củ',
        'category': 'Main Course',
        'price': 185000,
        'imageUrl': 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=400',
        'ingredients': ['Thịt bò Úc', 'Khoai tây', 'Ớt chuông', 'Hành tây', 'Sốt đặc biệt'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 25,
        'isAvailable': true,
        'rating': 4.8,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Cá chẽm hấp Hồng Kông',
        'description': 'Cá chẽm tươi hấp kiểu Hồng Kông với xì dầu và gừng',
        'category': 'Main Course',
        'price': 220000,
        'imageUrl': 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?w=400',
        'ingredients': ['Cá chẽm', 'Gừng', 'Hành lá', 'Xì dầu', 'Dầu mè'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 30,
        'isAvailable': true,
        'rating': 4.6,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Gà nướng mật ong',
        'description': 'Đùi gà nướng mật ong thơm lừng với khoai tây nghiền',
        'category': 'Main Course',
        'price': 145000,
        'imageUrl': 'https://images.unsplash.com/photo-1598103442097-8b74394b95c6?w=400',
        'ingredients': ['Đùi gà', 'Mật ong', 'Tỏi', 'Khoai tây', 'Rau củ nướng'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 35,
        'isAvailable': true,
        'rating': 4.4,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Tôm sú nướng muối ớt',
        'description': 'Tôm sú tươi nướng với muối ớt cay nồng',
        'category': 'Main Course',
        'price': 280000,
        'imageUrl': 'https://images.unsplash.com/photo-1565680018434-b513d5e5fd47?w=400',
        'ingredients': ['Tôm sú', 'Muối ớt', 'Tỏi', 'Mỡ hành', 'Chanh'],
        'isVegetarian': false,
        'isSpicy': true,
        'preparationTime': 20,
        'isAvailable': true,
        'rating': 4.9,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Cơm chiên dương châu',
        'description': 'Cơm chiên với tôm, thịt xá xíu, trứng và rau củ',
        'category': 'Main Course',
        'price': 85000,
        'imageUrl': 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=400',
        'ingredients': ['Cơm', 'Tôm', 'Xá xíu', 'Trứng', 'Đậu Hà Lan', 'Cà rốt'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 15,
        'isAvailable': true,
        'rating': 4.2,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Đậu hũ sốt cà cay',
        'description': 'Đậu hũ non sốt cà chua cay, món chay ngon miệng',
        'category': 'Main Course',
        'price': 65000,
        'imageUrl': 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
        'ingredients': ['Đậu hũ non', 'Cà chua', 'Ớt', 'Hành tỏi', 'Rau mùi'],
        'isVegetarian': true,
        'isSpicy': true,
        'preparationTime': 15,
        'isAvailable': true,
        'rating': 4.1,
        'createdAt': Timestamp.now(),
      },

      // Soup (4 món)
      {
        'name': 'Súp hải sản',
        'description': 'Súp kem hải sản thơm ngon với tôm, mực, nghêu',
        'category': 'Soup',
        'price': 75000,
        'imageUrl': 'https://images.unsplash.com/photo-1547592166-23ac45744acd?w=400',
        'ingredients': ['Tôm', 'Mực', 'Nghêu', 'Kem tươi', 'Hành tây'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 20,
        'isAvailable': true,
        'rating': 4.3,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Súp gà nấm',
        'description': 'Súp gà nấm hương thơm ngọt, bổ dưỡng',
        'category': 'Soup',
        'price': 55000,
        'imageUrl': 'https://images.unsplash.com/photo-1613844237701-8f3664fc2eff?w=400',
        'ingredients': ['Gà', 'Nấm hương', 'Ngô ngọt', 'Trứng', 'Hành lá'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 25,
        'isAvailable': true,
        'rating': 4.4,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Canh chua cá lóc',
        'description': 'Canh chua miền Tây đậm đà với cá lóc tươi',
        'category': 'Soup',
        'price': 95000,
        'imageUrl': 'https://images.unsplash.com/photo-1594756202469-9ff9799b2e4e?w=400',
        'ingredients': ['Cá lóc', 'Me', 'Thơm', 'Cà chua', 'Đậu bắp', 'Giá'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 30,
        'isAvailable': true,
        'rating': 4.7,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Súp rau củ chay',
        'description': 'Súp rau củ thanh đạm, giàu vitamin',
        'category': 'Soup',
        'price': 45000,
        'imageUrl': 'https://images.unsplash.com/photo-1603105037880-880cd4edfb0d?w=400',
        'ingredients': ['Cà rốt', 'Khoai tây', 'Bông cải', 'Đậu Hà Lan', 'Ngô'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 20,
        'isAvailable': true,
        'rating': 4.0,
        'createdAt': Timestamp.now(),
      },

      // Dessert (3 món)
      {
        'name': 'Chè khúc bạch',
        'description': 'Chè khúc bạch mát lạnh với nhãn, vải, agar',
        'category': 'Dessert',
        'price': 35000,
        'imageUrl': 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400',
        'ingredients': ['Sữa tươi', 'Agar', 'Nhãn', 'Vải', 'Đường'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 10,
        'isAvailable': true,
        'rating': 4.5,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Bánh flan caramel',
        'description': 'Bánh flan mềm mịn với caramel thơm ngậy',
        'category': 'Dessert',
        'price': 30000,
        'imageUrl': 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400',
        'ingredients': ['Trứng', 'Sữa', 'Đường', 'Vani'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 5,
        'isAvailable': true,
        'rating': 4.6,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Kem dừa trái dừa',
        'description': 'Kem dừa béo ngậy phục vụ trong trái dừa tươi',
        'category': 'Dessert',
        'price': 55000,
        'imageUrl': 'https://images.unsplash.com/photo-1497034825429-c343d7c6a68f?w=400',
        'ingredients': ['Dừa tươi', 'Kem', 'Đậu phộng', 'Dừa nạo'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 5,
        'isAvailable': false, // Hết món
        'rating': 4.8,
        'createdAt': Timestamp.now(),
      },

      // Beverage (3 món)
      {
        'name': 'Trà đào cam sả',
        'description': 'Trà đào thanh mát với cam và sả thơm',
        'category': 'Beverage',
        'price': 35000,
        'imageUrl': 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400',
        'ingredients': ['Trà xanh', 'Đào', 'Cam', 'Sả', 'Đường'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 5,
        'isAvailable': true,
        'rating': 4.4,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Sinh tố bơ',
        'description': 'Sinh tố bơ béo ngậy, thơm ngon bổ dưỡng',
        'category': 'Beverage',
        'price': 45000,
        'imageUrl': 'https://images.unsplash.com/photo-1638176066666-ffb2f013c7dd?w=400',
        'ingredients': ['Bơ', 'Sữa đặc', 'Đá', 'Sữa tươi'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 5,
        'isAvailable': true,
        'rating': 4.5,
        'createdAt': Timestamp.now(),
      },
      {
        'name': 'Cà phê sữa đá',
        'description': 'Cà phê phin truyền thống Việt Nam với sữa đặc',
        'category': 'Beverage',
        'price': 30000,
        'imageUrl': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400',
        'ingredients': ['Cà phê', 'Sữa đặc', 'Đá'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 5,
        'isAvailable': true,
        'rating': 4.7,
        'createdAt': Timestamp.now(),
      },
    ];

    for (var item in menuItems) {
      await FirebaseService.menuItemsCollection.add(item);
    }
    print('Đã tạo ${menuItems.length} menu items mẫu');
  }

  // Tạo 10 reservations mẫu
  static Future<void> _createSampleReservations() async {
    // Lấy danh sách customers và menu items để reference
    final customersSnapshot = await FirebaseService.customersCollection.get();
    final menuItemsSnapshot = await FirebaseService.menuItemsCollection.get();

    if (customersSnapshot.docs.isEmpty || menuItemsSnapshot.docs.isEmpty) {
      print('Cần có customers và menu items trước khi tạo reservations');
      return;
    }

    final customerIds = customersSnapshot.docs.map((doc) => doc.id).toList();
    final menuItems = menuItemsSnapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return {
        'itemId': doc.id,
        'itemName': data['name'],
        'price': data['price'],
      };
    }).toList();

    final reservations = [
      // Pending
      {
        'customerId': customerIds[0],
        'reservationDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 2))),
        'numberOfGuests': 4,
        'tableNumber': null,
        'status': 'pending',
        'specialRequests': 'Cần ghế cho trẻ em',
        'orderItems': [
          {'itemId': menuItems[0]['itemId'], 'itemName': menuItems[0]['itemName'], 'quantity': 2, 'price': menuItems[0]['price']},
          {'itemId': menuItems[4]['itemId'], 'itemName': menuItems[4]['itemName'], 'quantity': 1, 'price': menuItems[4]['price']},
        ],
        'subtotal': 275000.0,
        'serviceCharge': 27500.0,
        'discount': 0.0,
        'total': 302500.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Confirmed
      {
        'customerId': customerIds[1],
        'reservationDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 1))),
        'numberOfGuests': 2,
        'tableNumber': 'A5',
        'status': 'confirmed',
        'specialRequests': 'Bàn gần cửa sổ',
        'orderItems': [
          {'itemId': menuItems[2]['itemId'], 'itemName': menuItems[2]['itemName'], 'quantity': 2, 'price': menuItems[2]['price']},
          {'itemId': menuItems[9]['itemId'], 'itemName': menuItems[9]['itemName'], 'quantity': 1, 'price': menuItems[9]['price']},
        ],
        'subtotal': 135000.0,
        'serviceCharge': 13500.0,
        'discount': 0.0,
        'total': 148500.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Seated
      {
        'customerId': customerIds[2],
        'reservationDate': Timestamp.fromDate(DateTime.now()),
        'numberOfGuests': 6,
        'tableNumber': 'B2',
        'status': 'seated',
        'specialRequests': null,
        'orderItems': [
          {'itemId': menuItems[4]['itemId'], 'itemName': menuItems[4]['itemName'], 'quantity': 2, 'price': menuItems[4]['price']},
          {'itemId': menuItems[7]['itemId'], 'itemName': menuItems[7]['itemName'], 'quantity': 1, 'price': menuItems[7]['price']},
          {'itemId': menuItems[10]['itemId'], 'itemName': menuItems[10]['itemName'], 'quantity': 2, 'price': menuItems[10]['price']},
        ],
        'subtotal': 800000.0,
        'serviceCharge': 80000.0,
        'discount': 0.0,
        'total': 880000.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Completed
      {
        'customerId': customerIds[3],
        'reservationDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 1))),
        'numberOfGuests': 3,
        'tableNumber': 'C1',
        'status': 'completed',
        'specialRequests': null,
        'orderItems': [
          {'itemId': menuItems[5]['itemId'], 'itemName': menuItems[5]['itemName'], 'quantity': 1, 'price': menuItems[5]['price']},
          {'itemId': menuItems[8]['itemId'], 'itemName': menuItems[8]['itemName'], 'quantity': 2, 'price': menuItems[8]['price']},
        ],
        'subtotal': 390000.0,
        'serviceCharge': 39000.0,
        'discount': 50000.0,
        'total': 379000.0,
        'paymentMethod': 'card',
        'paymentStatus': 'paid',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Completed (cash)
      {
        'customerId': customerIds[4],
        'reservationDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 2))),
        'numberOfGuests': 2,
        'tableNumber': 'A3',
        'status': 'completed',
        'specialRequests': 'Sinh nhật',
        'orderItems': [
          {'itemId': menuItems[6]['itemId'], 'itemName': menuItems[6]['itemName'], 'quantity': 2, 'price': menuItems[6]['price']},
          {'itemId': menuItems[14]['itemId'], 'itemName': menuItems[14]['itemName'], 'quantity': 2, 'price': menuItems[14]['price']},
          {'itemId': menuItems[17]['itemId'], 'itemName': menuItems[17]['itemName'], 'quantity': 2, 'price': menuItems[17]['price']},
        ],
        'subtotal': 430000.0,
        'serviceCharge': 43000.0,
        'discount': 120000.0,
        'total': 353000.0,
        'paymentMethod': 'cash',
        'paymentStatus': 'paid',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Cancelled
      {
        'customerId': customerIds[0],
        'reservationDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 3))),
        'numberOfGuests': 5,
        'tableNumber': null,
        'status': 'cancelled',
        'specialRequests': null,
        'orderItems': [],
        'subtotal': 0.0,
        'serviceCharge': 0.0,
        'discount': 0.0,
        'total': 0.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // No show
      {
        'customerId': customerIds[1],
        'reservationDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 4))),
        'numberOfGuests': 4,
        'tableNumber': 'D1',
        'status': 'no_show',
        'specialRequests': null,
        'orderItems': [],
        'subtotal': 0.0,
        'serviceCharge': 0.0,
        'discount': 0.0,
        'total': 0.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Completed (online)
      {
        'customerId': customerIds[2],
        'reservationDate': Timestamp.fromDate(DateTime.now().subtract(const Duration(days: 5))),
        'numberOfGuests': 8,
        'tableNumber': 'VIP1',
        'status': 'completed',
        'specialRequests': 'Tiệc gia đình',
        'orderItems': [
          {'itemId': menuItems[4]['itemId'], 'itemName': menuItems[4]['itemName'], 'quantity': 3, 'price': menuItems[4]['price']},
          {'itemId': menuItems[7]['itemId'], 'itemName': menuItems[7]['itemName'], 'quantity': 2, 'price': menuItems[7]['price']},
          {'itemId': menuItems[12]['itemId'], 'itemName': menuItems[12]['itemName'], 'quantity': 2, 'price': menuItems[12]['price']},
          {'itemId': menuItems[15]['itemId'], 'itemName': menuItems[15]['itemName'], 'quantity': 4, 'price': menuItems[15]['price']},
        ],
        'subtotal': 1405000.0,
        'serviceCharge': 140500.0,
        'discount': 200000.0,
        'total': 1345500.0,
        'paymentMethod': 'online',
        'paymentStatus': 'paid',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Pending (new)
      {
        'customerId': customerIds[3],
        'reservationDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 3))),
        'numberOfGuests': 2,
        'tableNumber': null,
        'status': 'pending',
        'specialRequests': 'Kỷ niệm ngày cưới',
        'orderItems': [],
        'subtotal': 0.0,
        'serviceCharge': 0.0,
        'discount': 0.0,
        'total': 0.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      // Confirmed (upcoming)
      {
        'customerId': customerIds[4],
        'reservationDate': Timestamp.fromDate(DateTime.now().add(const Duration(hours: 5))),
        'numberOfGuests': 4,
        'tableNumber': 'B5',
        'status': 'confirmed',
        'specialRequests': null,
        'orderItems': [
          {'itemId': menuItems[3]['itemId'], 'itemName': menuItems[3]['itemName'], 'quantity': 2, 'price': menuItems[3]['price']},
          {'itemId': menuItems[6]['itemId'], 'itemName': menuItems[6]['itemName'], 'quantity': 2, 'price': menuItems[6]['price']},
        ],
        'subtotal': 420000.0,
        'serviceCharge': 42000.0,
        'discount': 0.0,
        'total': 462000.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
    ];

    for (var reservation in reservations) {
      await FirebaseService.reservationsCollection.add(reservation);
    }
    print('Đã tạo ${reservations.length} reservations mẫu');
  }
}
