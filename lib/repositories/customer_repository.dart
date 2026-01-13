import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';
import '../services/firebase_service.dart';

class CustomerRepository {
  final CollectionReference _customersCollection =
      FirebaseService.customersCollection;

  // Thêm Customer mới
  Future<String> addCustomer(CustomerModel customer) async {
    try {
      DocumentReference docRef =
          await _customersCollection.add(customer.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm khách hàng: $e');
    }
  }

  // Thêm Customer với ID tùy chỉnh
  Future<void> addCustomerWithId(String customerId, CustomerModel customer) async {
    try {
      await _customersCollection.doc(customerId).set(customer.toMap());
    } catch (e) {
      throw Exception('Lỗi khi thêm khách hàng: $e');
    }
  }

  // Lấy Customer theo ID
  Future<CustomerModel?> getCustomerById(String customerId) async {
    try {
      DocumentSnapshot doc = await _customersCollection.doc(customerId).get();
      if (doc.exists) {
        return CustomerModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin khách hàng: $e');
    }
  }

  // Lấy Customer theo email
  Future<CustomerModel?> getCustomerByEmail(String email) async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      if (querySnapshot.docs.isNotEmpty) {
        return CustomerModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin khách hàng: $e');
    }
  }

  // Lấy tất cả Customers
  Future<List<CustomerModel>> getAllCustomers() async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection.get();
      return querySnapshot.docs
          .map((doc) => CustomerModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách khách hàng: $e');
    }
  }

  // Stream để lấy tất cả Customers (real-time)
  Stream<List<CustomerModel>> getAllCustomersStream() {
    return _customersCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => CustomerModel.fromFirestore(doc))
          .toList();
    });
  }

  // Cập nhật Customer
  Future<void> updateCustomer(String customerId, CustomerModel customer) async {
    try {
      await _customersCollection.doc(customerId).update(customer.toMap());
    } catch (e) {
      throw Exception('Lỗi khi cập nhật khách hàng: $e');
    }
  }

  // Cập nhật một số trường của Customer
  Future<void> updateCustomerFields(
      String customerId, Map<String, dynamic> fields) async {
    try {
      await _customersCollection.doc(customerId).update(fields);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật khách hàng: $e');
    }
  }

  // Cập nhật Loyalty Points
  Future<void> updateLoyaltyPoints(String customerId, int points) async {
    try {
      await _customersCollection.doc(customerId).update({
        'loyaltyPoints': FieldValue.increment(points),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật điểm tích lũy: $e');
    }
  }

  // Xóa Customer
  Future<void> deleteCustomer(String customerId) async {
    try {
      await _customersCollection.doc(customerId).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa khách hàng: $e');
    }
  }

  // Kiểm tra email đã tồn tại chưa
  Future<bool> isEmailExists(String email) async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      throw Exception('Lỗi khi kiểm tra email: $e');
    }
  }

  // Tìm kiếm Customer theo tên
  Future<List<CustomerModel>> searchCustomersByName(String name) async {
    try {
      QuerySnapshot querySnapshot = await _customersCollection.get();
      return querySnapshot.docs
          .map((doc) => CustomerModel.fromFirestore(doc))
          .where((customer) =>
              customer.fullName.toLowerCase().contains(name.toLowerCase()))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm khách hàng: $e');
    }
  }
}
