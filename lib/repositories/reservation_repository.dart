import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../services/firebase_service.dart';
import 'customer_repository.dart';
import 'menu_item_repository.dart';

class ReservationRepository {
  final CollectionReference _reservationsCollection =
      FirebaseService.reservationsCollection;
  final CustomerRepository _customerRepository = CustomerRepository();
  final MenuItemRepository _menuItemRepository = MenuItemRepository();

  // Đặt bàn - Tạo reservation mới
  Future<String> createReservation({
    required String customerId,
    required Timestamp reservationDate,
    required int numberOfGuests,
    String? specialRequests,
  }) async {
    try {
      // Kiểm tra customer tồn tại
      CustomerModel? customer =
          await _customerRepository.getCustomerById(customerId);
      if (customer == null) {
        throw Exception('Khách hàng không tồn tại');
      }

      // Tạo reservation mới
      Timestamp now = Timestamp.now();
      Map<String, dynamic> reservationData = {
        'customerId': customerId,
        'reservationDate': reservationDate,
        'numberOfGuests': numberOfGuests,
        'tableNumber': null,
        'status': 'pending',
        'specialRequests': specialRequests,
        'orderItems': [],
        'subtotal': 0.0,
        'serviceCharge': 0.0,
        'discount': 0.0,
        'total': 0.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': now,
        'updatedAt': now,
      };

      DocumentReference docRef =
          await _reservationsCollection.add(reservationData);
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi đặt bàn: $e');
    }
  }

  // Thêm món vào đơn đặt bàn
  Future<void> addItemToReservation({
    required String reservationId,
    required String itemId,
    required int quantity,
  }) async {
    try {
      // Lấy thông tin món ăn
      MenuItemModel? menuItem =
          await _menuItemRepository.getMenuItemById(itemId);
      if (menuItem == null) {
        throw Exception('Món ăn không tồn tại');
      }

      // Kiểm tra món còn available không
      if (!menuItem.isAvailable) {
        throw Exception('Món "${menuItem.name}" hiện đã hết');
      }

      // Lấy reservation hiện tại
      DocumentSnapshot doc =
          await _reservationsCollection.doc(reservationId).get();
      if (!doc.exists) {
        throw Exception('Đặt bàn không tồn tại');
      }

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      List<dynamic> orderItems = List.from(data['orderItems'] ?? []);

      // Kiểm tra xem món đã có trong đơn chưa
      int existingIndex =
          orderItems.indexWhere((item) => item['itemId'] == itemId);

      if (existingIndex >= 0) {
        // Cập nhật số lượng nếu món đã có
        orderItems[existingIndex]['quantity'] += quantity;
      } else {
        // Thêm món mới
        orderItems.add({
          'itemId': itemId,
          'itemName': menuItem.name,
          'quantity': quantity,
          'price': menuItem.price,
        });
      }

      // Tính lại subtotal, serviceCharge, total
      double subtotal = 0;
      for (var item in orderItems) {
        subtotal += (item['price'] as num) * (item['quantity'] as num);
      }
      double serviceCharge = subtotal * 0.1; // 10% phí phục vụ
      double total = subtotal + serviceCharge;

      // Cập nhật vào Firestore
      await _reservationsCollection.doc(reservationId).update({
        'orderItems': orderItems,
        'subtotal': subtotal,
        'serviceCharge': serviceCharge,
        'total': total,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi thêm món: $e');
    }
  }

  // Cập nhật số lượng món trong đơn
  Future<void> updateItemQuantity({
    required String reservationId,
    required String itemId,
    required int newQuantity,
  }) async {
    try {
      DocumentSnapshot doc =
          await _reservationsCollection.doc(reservationId).get();
      if (!doc.exists) {
        throw Exception('Đặt bàn không tồn tại');
      }

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      List<dynamic> orderItems = List.from(data['orderItems'] ?? []);

      if (newQuantity <= 0) {
        // Xóa món nếu số lượng <= 0
        orderItems.removeWhere((item) => item['itemId'] == itemId);
      } else {
        // Cập nhật số lượng
        int index = orderItems.indexWhere((item) => item['itemId'] == itemId);
        if (index >= 0) {
          orderItems[index]['quantity'] = newQuantity;
        }
      }

      // Tính lại subtotal, serviceCharge, total
      double subtotal = 0;
      for (var item in orderItems) {
        subtotal += (item['price'] as num) * (item['quantity'] as num);
      }
      double serviceCharge = subtotal * 0.1;
      double total = subtotal + serviceCharge;

      await _reservationsCollection.doc(reservationId).update({
        'orderItems': orderItems,
        'subtotal': subtotal,
        'serviceCharge': serviceCharge,
        'total': total,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật số lượng: $e');
    }
  }

  // Xóa món khỏi đơn
  Future<void> removeItemFromReservation({
    required String reservationId,
    required String itemId,
  }) async {
    try {
      await updateItemQuantity(
        reservationId: reservationId,
        itemId: itemId,
        newQuantity: 0,
      );
    } catch (e) {
      throw Exception('Lỗi khi xóa món: $e');
    }
  }

  // Xác nhận đặt bàn
  Future<void> confirmReservation({
    required String reservationId,
    required String tableNumber,
  }) async {
    try {
      await _reservationsCollection.doc(reservationId).update({
        'status': 'confirmed',
        'tableNumber': tableNumber,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi xác nhận đặt bàn: $e');
    }
  }

  // Cập nhật trạng thái thành "seated"
  Future<void> seatReservation(String reservationId) async {
    try {
      await _reservationsCollection.doc(reservationId).update({
        'status': 'seated',
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật trạng thái: $e');
    }
  }

  // Thanh toán
  Future<void> payReservation({
    required String reservationId,
    required String paymentMethod,
  }) async {
    try {
      // Lấy thông tin reservation
      DocumentSnapshot doc =
          await _reservationsCollection.doc(reservationId).get();
      if (!doc.exists) {
        throw Exception('Đặt bàn không tồn tại');
      }

      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      String customerId = data['customerId'];
      double subtotal = (data['subtotal'] ?? 0).toDouble();
      double serviceCharge = (data['serviceCharge'] ?? 0).toDouble();

      // Lấy thông tin customer để lấy loyaltyPoints
      CustomerModel? customer =
          await _customerRepository.getCustomerById(customerId);
      if (customer == null) {
        throw Exception('Khách hàng không tồn tại');
      }

      int currentLoyaltyPoints = customer.loyaltyPoints;

      // Tính discount từ loyaltyPoints (1 point = 1000đ, tối đa 50% total)
      double maxDiscount = (subtotal + serviceCharge) * 0.5; // 50% total
      double discountFromPoints =
          currentLoyaltyPoints * 1000.0; // 1 point = 1000đ
      double actualDiscount =
          discountFromPoints > maxDiscount ? maxDiscount : discountFromPoints;

      // Số points sẽ sử dụng
      int pointsUsed = (actualDiscount / 1000).floor();

      // Tính total sau discount
      double totalBeforeDiscount = subtotal + serviceCharge;
      double finalTotal = totalBeforeDiscount - actualDiscount;
      if (finalTotal < 0) finalTotal = 0;

      // Tính loyaltyPoints mới (1% của total)
      int newPoints = (finalTotal * 0.01).floor();

      // Cập nhật reservation
      await _reservationsCollection.doc(reservationId).update({
        'discount': actualDiscount,
        'total': finalTotal,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'paid',
        'status': 'completed',
        'updatedAt': Timestamp.now(),
      });

      // Cập nhật loyaltyPoints cho customer (cộng mới, trừ đã dùng)
      int netPoints = newPoints - pointsUsed;
      await _customerRepository.updateLoyaltyPoints(customerId, netPoints);
    } catch (e) {
      throw Exception('Lỗi khi thanh toán: $e');
    }
  }

  // Hủy đặt bàn
  Future<void> cancelReservation(String reservationId) async {
    try {
      await _reservationsCollection.doc(reservationId).update({
        'status': 'cancelled',
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Lỗi khi hủy đặt bàn: $e');
    }
  }

  // Lấy reservation theo ID
  Future<ReservationModel?> getReservationById(String reservationId) async {
    try {
      DocumentSnapshot doc =
          await _reservationsCollection.doc(reservationId).get();
      if (doc.exists) {
        return ReservationModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin đặt bàn: $e');
    }
  }

  // Lấy tất cả reservations
  Future<List<ReservationModel>> getAllReservations() async {
    try {
      QuerySnapshot querySnapshot = await _reservationsCollection
          .orderBy('reservationDate', descending: true)
          .get();
      return querySnapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách đặt bàn: $e');
    }
  }

  // Lấy reservations theo customerId
  Future<List<ReservationModel>> getReservationsByCustomer(
      String customerId) async {
    try {
      QuerySnapshot querySnapshot = await _reservationsCollection
          .where('customerId', isEqualTo: customerId)
          .get();
      List<ReservationModel> reservations = querySnapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
      // Sort phía client để tránh cần composite index
      reservations.sort((a, b) => b.reservationDate.compareTo(a.reservationDate));
      return reservations;
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách đặt bàn của khách hàng: $e');
    }
  }

  // Stream lấy reservations theo customerId (real-time)
  Stream<List<ReservationModel>> getReservationsByCustomerStream(
      String customerId) {
    return _reservationsCollection
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) {
      List<ReservationModel> reservations = snapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
      // Sort phía client để tránh cần composite index
      reservations.sort((a, b) => b.reservationDate.compareTo(a.reservationDate));
      return reservations;
    });
  }

  // Lấy reservations theo ngày (format: "yyyy-MM-dd")
  Future<List<ReservationModel>> getReservationsByDate(String date) async {
    try {
      // Parse date string to get start and end of day
      List<String> parts = date.split('-');
      int year = int.parse(parts[0]);
      int month = int.parse(parts[1]);
      int day = int.parse(parts[2]);

      DateTime startOfDay = DateTime(year, month, day, 0, 0, 0);
      DateTime endOfDay = DateTime(year, month, day, 23, 59, 59);

      Timestamp startTimestamp = Timestamp.fromDate(startOfDay);
      Timestamp endTimestamp = Timestamp.fromDate(endOfDay);

      QuerySnapshot querySnapshot = await _reservationsCollection
          .where('reservationDate', isGreaterThanOrEqualTo: startTimestamp)
          .where('reservationDate', isLessThanOrEqualTo: endTimestamp)
          .orderBy('reservationDate')
          .get();

      return querySnapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách đặt bàn theo ngày: $e');
    }
  }

  // Stream lấy tất cả reservations (real-time)
  Stream<List<ReservationModel>> getAllReservationsStream() {
    return _reservationsCollection
        .orderBy('reservationDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
    });
  }

  // Lấy reservations theo status
  Future<List<ReservationModel>> getReservationsByStatus(String status) async {
    try {
      QuerySnapshot querySnapshot = await _reservationsCollection
          .where('status', isEqualTo: status)
          .orderBy('reservationDate', descending: true)
          .get();
      return querySnapshot.docs
          .map((doc) => ReservationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách đặt bàn theo trạng thái: $e');
    }
  }

  // Xóa reservation
  Future<void> deleteReservation(String reservationId) async {
    try {
      await _reservationsCollection.doc(reservationId).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa đặt bàn: $e');
    }
  }
}
