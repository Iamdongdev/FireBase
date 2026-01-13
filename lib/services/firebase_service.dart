import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';

class FirebaseService {
  static FirebaseFirestore? _firestore;

  // Khởi tạo Firebase
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    _firestore = FirebaseFirestore.instance;
  }

  // Lấy instance của Firestore
  static FirebaseFirestore get firestore {
    if (_firestore == null) {
      throw Exception('Firebase chưa được khởi tạo. Hãy gọi FirebaseService.initialize() trước.');
    }
    return _firestore!;
  }

  // Collection references
  static CollectionReference get customersCollection =>
      firestore.collection('customers');

  static CollectionReference get menuItemsCollection =>
      firestore.collection('menu_items');

  static CollectionReference get reservationsCollection =>
      firestore.collection('reservations');
}
