// File: lib/screens/admin_screen.dart
// Màn hình Admin quản lý đơn đặt hàng
// Sinh viên: Dương Ngọc Đông - MSV: 1771020158

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../utils/sample_data.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ReservationRepository _reservationRepository = ReservationRepository();
  final CustomerRepository _customerRepository = CustomerRepository();
  final MenuItemRepository _menuItemRepository = MenuItemRepository();

  String _selectedStatus = 'all';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Tạo dữ liệu mẫu
  Future<void> _initSampleData() async {
    setState(() => _isLoading = true);
    try {
      await SampleData.initSampleData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Đã tạo dữ liệu mẫu thành công!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔧 Admin Panel - 1771020158'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.orange,
          tabs: const [
            Tab(icon: Icon(Icons.receipt_long), text: 'Đơn hàng'),
            Tab(icon: Icon(Icons.people), text: 'Khách hàng'),
            Tab(icon: Icon(Icons.restaurant_menu), text: 'Menu'),
            Tab(icon: Icon(Icons.settings), text: 'Cài đặt'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildReservationsTab(),
          _buildCustomersTab(),
          _buildMenuItemsTab(),
          _buildSettingsTab(),
        ],
      ),
    );
  }

  // ==================== TAB 1: QUẢN LÝ ĐƠN HÀNG ====================
  Widget _buildReservationsTab() {
    return Column(
      children: [
        // Filter bar
        Container(
          padding: const EdgeInsets.all(12),
          color: Colors.grey[100],
          child: Row(
            children: [
              const Text('Lọc: ', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'Tất cả'),
                      _buildFilterChip('pending', 'Chờ xử lý'),
                      _buildFilterChip('confirmed', 'Đã xác nhận'),
                      _buildFilterChip('completed', 'Hoàn thành'),
                      _buildFilterChip('cancelled', 'Đã hủy'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Reservations list
        Expanded(
          child: StreamBuilder<List<ReservationModel>>(
            stream: _reservationRepository.getAllReservationsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Lỗi: ${snapshot.error}'));
              }
              List<ReservationModel> reservations = snapshot.data ?? [];

              // Filter by status
              if (_selectedStatus != 'all') {
                reservations = reservations
                    .where((r) => r.status == _selectedStatus)
                    .toList();
              }

              if (reservations.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Chưa có đơn đặt hàng nào'),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: reservations.length,
                itemBuilder: (context, index) {
                  return _buildReservationCard(reservations[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String status, String label) {
    bool isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedStatus = status);
        },
        selectedColor: Colors.deepPurple[100],
        checkmarkColor: Colors.deepPurple,
      ),
    );
  }

  Widget _buildReservationCard(ReservationModel reservation) {
    Color statusColor = _getStatusColor(reservation.status);
    String statusText = _getStatusText(reservation.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(Icons.receipt, color: statusColor),
        ),
        title: Text(
          'Đơn #${reservation.id?.substring(0, 8) ?? 'N/A'}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('dd/MM/yyyy HH:mm')
                  .format(reservation.reservationDate.toDate()),
            ),
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(color: statusColor, fontSize: 12),
              ),
            ),
          ],
        ),
        trailing: Text(
          NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
              .format(reservation.total),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Khách hàng ID:', reservation.customerId),
                _buildInfoRow('Số khách:', '${reservation.numberOfGuests} người'),
                _buildInfoRow('Bàn số:', reservation.tableNumber ?? 'Chưa xếp'),
                _buildInfoRow('Thanh toán:', _getPaymentStatusText(reservation.paymentStatus)),
                if (reservation.specialRequests != null &&
                    reservation.specialRequests!.isNotEmpty)
                  _buildInfoRow('Ghi chú:', reservation.specialRequests!),
                const Divider(),
                const Text('Món đã đặt:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ...reservation.orderItems.map((item) => Padding(
                      padding: const EdgeInsets.only(left: 16, top: 4),
                      child: Text('• ${item.itemName} x${item.quantity}'),
                    )),
                const Divider(),
                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (reservation.status == 'pending')
                      ElevatedButton.icon(
                        onPressed: () => _updateReservationStatus(
                            reservation.id!, 'confirmed'),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Xác nhận'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    if (reservation.status == 'confirmed')
                      ElevatedButton.icon(
                        onPressed: () => _updateReservationStatus(
                            reservation.id!, 'completed'),
                        icon: const Icon(Icons.done_all, size: 18),
                        label: const Text('Hoàn thành'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    if (reservation.status != 'cancelled' &&
                        reservation.status != 'completed')
                      OutlinedButton.icon(
                        onPressed: () => _updateReservationStatus(
                            reservation.id!, 'cancelled'),
                        icon: const Icon(Icons.cancel, size: 18),
                        label: const Text('Hủy'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                      ),
                    IconButton(
                      onPressed: () => _assignTable(reservation),
                      icon: const Icon(Icons.table_restaurant),
                      tooltip: 'Xếp bàn',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _updateReservationStatus(String id, String status) async {
    try {
      await _reservationRepository.updateReservationStatus(id, status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Đã cập nhật trạng thái: ${_getStatusText(status)}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _assignTable(ReservationModel reservation) async {
    final controller = TextEditingController(text: reservation.tableNumber);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xếp bàn'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Số bàn',
            hintText: 'Ví dụ: A1, B2, VIP1...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      try {
        await _reservationRepository.assignTable(reservation.id!, result);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Đã xếp bàn: $result'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Lỗi: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Chờ xử lý';
      case 'confirmed':
        return 'Đã xác nhận';
      case 'completed':
        return 'Hoàn thành';
      case 'cancelled':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  String _getPaymentStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Chưa thanh toán';
      case 'paid':
        return 'Đã thanh toán';
      default:
        return status;
    }
  }

  // ==================== TAB 2: QUẢN LÝ KHÁCH HÀNG ====================
  Widget _buildCustomersTab() {
    return StreamBuilder<List<CustomerModel>>(
      stream: _customerRepository.getAllCustomersStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }
        List<CustomerModel> customers = snapshot.data ?? [];

        if (customers.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('Chưa có khách hàng nào'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: customers.length,
          itemBuilder: (context, index) {
            CustomerModel customer = customers[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.deepPurple[100],
                  child: Text(
                    customer.fullName.isNotEmpty
                        ? customer.fullName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(customer.fullName),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.email),
                    Text('📞 ${customer.phoneNumber}'),
                    Row(
                      children: [
                        const Icon(Icons.stars, size: 16, color: Colors.amber),
                        Text(' ${customer.loyaltyPoints} điểm'),
                      ],
                    ),
                  ],
                ),
                isThreeLine: true,
                trailing: Switch(
                  value: customer.isActive,
                  onChanged: (value) async {
                    try {
                      await FirebaseFirestore.instance
                          .collection('customers')
                          .doc(customer.id)
                          .update({'isActive': value});
                    } catch (e) {
                      // ignore
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==================== TAB 3: QUẢN LÝ MENU ====================
  Widget _buildMenuItemsTab() {
    return StreamBuilder<List<MenuItemModel>>(
      stream: _menuItemRepository.getAllMenuItemsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }
        List<MenuItemModel> items = snapshot.data ?? [];

        if (items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.restaurant_menu, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('Chưa có món ăn nào'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: items.length,
          itemBuilder: (context, index) {
            MenuItemModel item = items[index];
            return Card(
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? Image.network(
                          item.imageUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey[300],
                            child: const Icon(Icons.fastfood),
                          ),
                        )
                      : Container(
                          width: 60,
                          height: 60,
                          color: Colors.grey[300],
                          child: const Icon(Icons.fastfood),
                        ),
                ),
                title: Row(
                  children: [
                    Expanded(child: Text(item.name)),
                    if (item.isVegetarian)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('🌱',
                            style: TextStyle(fontSize: 12)),
                      ),
                    if (item.isSpicy)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red[100],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('🌶️',
                            style: TextStyle(fontSize: 12)),
                      ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
                          .format(item.price),
                      style: const TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold),
                    ),
                    Text('Danh mục: ${item.category}'),
                  ],
                ),
                isThreeLine: true,
                trailing: Switch(
                  value: item.isAvailable,
                  activeColor: Colors.green,
                  onChanged: (value) async {
                    try {
                      await _menuItemRepository.updateMenuItem(
                        item.id!,
                        {'isAvailable': value},
                      );
                    } catch (e) {
                      // ignore
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==================== TAB 4: CÀI ĐẶT ====================
  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Thông tin sinh viên
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '👨‍🎓 Thông tin sinh viên',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                _buildInfoRow('Họ tên:', 'Dương Ngọc Đông'),
                _buildInfoRow('MSV:', '1771020158'),
                _buildInfoRow('Ngày sinh:', '20/06/2005'),
                _buildInfoRow('Môn học:', 'Lập trình Mobile'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Tạo dữ liệu mẫu
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📊 Dữ liệu mẫu',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                const Text(
                  'Nhấn nút bên dưới để tự động tạo dữ liệu mẫu gồm:\n'
                  '• 5 Khách hàng\n'
                  '• 20 Món ăn (các danh mục)\n'
                  '• 10 Đơn đặt bàn',
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _initSampleData,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.add_circle),
                    label: Text(_isLoading
                        ? 'Đang tạo dữ liệu...'
                        : 'Tạo dữ liệu mẫu'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Thống kê
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📈 Thống kê nhanh',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                FutureBuilder<Map<String, int>>(
                  future: _getStats(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    Map<String, int> stats = snapshot.data!;
                    return Column(
                      children: [
                        _buildStatRow(
                            Icons.people, 'Khách hàng', stats['customers']!),
                        _buildStatRow(Icons.restaurant_menu, 'Món ăn',
                            stats['menuItems']!),
                        _buildStatRow(Icons.receipt_long, 'Đơn đặt bàn',
                            stats['reservations']!),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(IconData icon, String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurple),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            count.toString(),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, int>> _getStats() async {
    try {
      final customers =
          await FirebaseFirestore.instance.collection('customers').get();
      final menuItems =
          await FirebaseFirestore.instance.collection('menu_items').get();
      final reservations =
          await FirebaseFirestore.instance.collection('reservations').get();

      return {
        'customers': customers.docs.length,
        'menuItems': menuItems.docs.length,
        'reservations': reservations.docs.length,
      };
    } catch (e) {
      return {'customers': 0, 'menuItems': 0, 'reservations': 0};
    }
  }
}
