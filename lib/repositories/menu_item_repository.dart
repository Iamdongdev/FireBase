import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item_model.dart';
import '../services/firebase_service.dart';

class MenuItemRepository {
  final CollectionReference _menuItemsCollection =
      FirebaseService.menuItemsCollection;

  // Thêm MenuItem mới
  Future<String> addMenuItem(MenuItemModel menuItem) async {
    try {
      DocumentReference docRef =
          await _menuItemsCollection.add(menuItem.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm món ăn: $e');
    }
  }

  // Thêm MenuItem với ID tùy chỉnh
  Future<void> addMenuItemWithId(String itemId, MenuItemModel menuItem) async {
    try {
      await _menuItemsCollection.doc(itemId).set(menuItem.toMap());
    } catch (e) {
      throw Exception('Lỗi khi thêm món ăn: $e');
    }
  }

  // Lấy MenuItem theo ID
  Future<MenuItemModel?> getMenuItemById(String itemId) async {
    try {
      DocumentSnapshot doc = await _menuItemsCollection.doc(itemId).get();
      if (doc.exists) {
        return MenuItemModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin món ăn: $e');
    }
  }

  // Lấy tất cả MenuItems
  Future<List<MenuItemModel>> getAllMenuItems() async {
    try {
      QuerySnapshot querySnapshot = await _menuItemsCollection.get();
      return querySnapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách món ăn: $e');
    }
  }

  // Stream để lấy tất cả MenuItems (real-time)
  Stream<List<MenuItemModel>> getAllMenuItemsStream() {
    return _menuItemsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    });
  }

  // Tìm kiếm MenuItems trong name, description, ingredients
  Future<List<MenuItemModel>> searchMenuItems(String keyword) async {
    try {
      QuerySnapshot querySnapshot = await _menuItemsCollection.get();
      String lowerKeyword = keyword.toLowerCase();
      
      return querySnapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .where((item) {
        // Tìm trong name
        if (item.name.toLowerCase().contains(lowerKeyword)) return true;
        // Tìm trong description
        if (item.description.toLowerCase().contains(lowerKeyword)) return true;
        // Tìm trong ingredients
        for (String ingredient in item.ingredients) {
          if (ingredient.toLowerCase().contains(lowerKeyword)) return true;
        }
        return false;
      }).toList();
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm món ăn: $e');
    }
  }

  // Stream tìm kiếm MenuItems (real-time)
  Stream<List<MenuItemModel>> searchMenuItemsStream(String keyword) {
    return _menuItemsCollection.snapshots().map((snapshot) {
      String lowerKeyword = keyword.toLowerCase();
      return snapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .where((item) {
        if (item.name.toLowerCase().contains(lowerKeyword)) return true;
        if (item.description.toLowerCase().contains(lowerKeyword)) return true;
        for (String ingredient in item.ingredients) {
          if (ingredient.toLowerCase().contains(lowerKeyword)) return true;
        }
        return false;
      }).toList();
    });
  }

  // Lọc MenuItems theo category
  Future<List<MenuItemModel>> getMenuItemsByCategory(String category) async {
    try {
      QuerySnapshot querySnapshot = await _menuItemsCollection
          .where('category', isEqualTo: category)
          .get();
      return querySnapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lọc món ăn theo danh mục: $e');
    }
  }

  // Stream lọc MenuItems theo category (real-time)
  Stream<List<MenuItemModel>> getMenuItemsByCategoryStream(String category) {
    return _menuItemsCollection
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    });
  }

  // Lọc MenuItems theo isVegetarian
  Future<List<MenuItemModel>> getVegetarianItems() async {
    try {
      QuerySnapshot querySnapshot = await _menuItemsCollection
          .where('isVegetarian', isEqualTo: true)
          .get();
      return querySnapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lọc món chay: $e');
    }
  }

  // Stream lọc món chay (real-time)
  Stream<List<MenuItemModel>> getVegetarianItemsStream() {
    return _menuItemsCollection
        .where('isVegetarian', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    });
  }

  // Lọc MenuItems theo isSpicy
  Future<List<MenuItemModel>> getSpicyItems() async {
    try {
      QuerySnapshot querySnapshot =
          await _menuItemsCollection.where('isSpicy', isEqualTo: true).get();
      return querySnapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lọc món cay: $e');
    }
  }

  // Stream lọc món cay (real-time)
  Stream<List<MenuItemModel>> getSpicyItemsStream() {
    return _menuItemsCollection
        .where('isSpicy', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    });
  }

  // Lọc MenuItems còn available
  Future<List<MenuItemModel>> getAvailableItems() async {
    try {
      QuerySnapshot querySnapshot = await _menuItemsCollection
          .where('isAvailable', isEqualTo: true)
          .get();
      return querySnapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lọc món còn phục vụ: $e');
    }
  }

  // Lọc với nhiều điều kiện
  Future<List<MenuItemModel>> filterMenuItems({
    String? category,
    bool? isVegetarian,
    bool? isSpicy,
    bool? isAvailable,
  }) async {
    try {
      Query query = _menuItemsCollection;

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      if (isVegetarian != null && isVegetarian) {
        query = query.where('isVegetarian', isEqualTo: true);
      }
      if (isSpicy != null && isSpicy) {
        query = query.where('isSpicy', isEqualTo: true);
      }
      if (isAvailable != null) {
        query = query.where('isAvailable', isEqualTo: isAvailable);
      }

      QuerySnapshot querySnapshot = await query.get();
      return querySnapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lọc món ăn: $e');
    }
  }

  // Stream lọc với nhiều điều kiện (real-time)
  Stream<List<MenuItemModel>> filterMenuItemsStream({
    String? category,
    bool? isVegetarian,
    bool? isSpicy,
    bool? isAvailable,
  }) {
    Query query = _menuItemsCollection;

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    if (isVegetarian != null && isVegetarian) {
      query = query.where('isVegetarian', isEqualTo: true);
    }
    if (isSpicy != null && isSpicy) {
      query = query.where('isSpicy', isEqualTo: true);
    }
    if (isAvailable != null) {
      query = query.where('isAvailable', isEqualTo: isAvailable);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc))
          .toList();
    });
  }

  // Cập nhật MenuItem
  Future<void> updateMenuItem(String itemId, MenuItemModel menuItem) async {
    try {
      await _menuItemsCollection.doc(itemId).update(menuItem.toMap());
    } catch (e) {
      throw Exception('Lỗi khi cập nhật món ăn: $e');
    }
  }

  // Cập nhật trạng thái available
  Future<void> updateAvailability(String itemId, bool isAvailable) async {
    try {
      await _menuItemsCollection.doc(itemId).update({
        'isAvailable': isAvailable,
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật trạng thái món ăn: $e');
    }
  }

  // Xóa MenuItem
  Future<void> deleteMenuItem(String itemId) async {
    try {
      await _menuItemsCollection.doc(itemId).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa món ăn: $e');
    }
  }

  // Lấy danh sách categories
  Future<List<String>> getCategories() async {
    try {
      QuerySnapshot querySnapshot = await _menuItemsCollection.get();
      Set<String> categories = {};
      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        if (data['category'] != null) {
          categories.add(data['category']);
        }
      }
      return categories.toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách danh mục: $e');
    }
  }
}
