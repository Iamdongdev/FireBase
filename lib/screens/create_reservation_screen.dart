import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';

class CreateReservationScreen extends StatefulWidget {
  final String customerId;

  const CreateReservationScreen({
    super.key,
    required this.customerId,
  });

  @override
  State<CreateReservationScreen> createState() => _CreateReservationScreenState();
}

class _CreateReservationScreenState extends State<CreateReservationScreen> {
  final ReservationRepository _reservationRepository = ReservationRepository();
  final MenuItemRepository _menuItemRepository = MenuItemRepository();
  final _specialRequestsController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  int _numberOfGuests = 2;
  
  bool _isLoading = false;
  String? _currentReservationId;
  ReservationModel? _currentReservation;
  
  @override
  void initState() {
    super.initState();
    _loadExistingReservation();
  }

  @override
  void dispose() {
    _specialRequestsController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingReservation() async {
    if (widget.customerId.isEmpty) return;
    
    try {
      List<ReservationModel> reservations = 
          await _reservationRepository.getReservationsByCustomer(widget.customerId);
      
      // Tìm reservation pending hoặc confirmed
      for (var res in reservations) {
        if (res.status == 'pending' || res.status == 'confirmed') {
          setState(() {
            _currentReservationId = res.reservationId;
            _currentReservation = res;
            _numberOfGuests = res.numberOfGuests;
            _selectedDate = res.reservationDate.toDate();
            _selectedTime = TimeOfDay.fromDateTime(res.reservationDate.toDate());
            if (res.specialRequests != null) {
              _specialRequestsController.text = res.specialRequests!;
            }
          });
          break;
        }
      }
    } catch (e) {
      debugPrint('Error loading reservation: $e');
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.orange,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.orange,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _createReservation() async {
    if (widget.customerId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng đăng nhập để đặt bàn'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Kết hợp ngày và giờ
      DateTime reservationDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      String reservationId = await _reservationRepository.createReservation(
        customerId: widget.customerId,
        reservationDate: Timestamp.fromDate(reservationDateTime),
        numberOfGuests: _numberOfGuests,
        specialRequests: _specialRequestsController.text.isNotEmpty
            ? _specialRequestsController.text
            : null,
      );

      setState(() {
        _currentReservationId = reservationId;
      });
      
      // Load reservation mới tạo
      _currentReservation = await _reservationRepository.getReservationById(reservationId);
      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đặt bàn thành công! Bạn có thể thêm món ngay bây giờ.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _addMenuItem(MenuItemModel item) async {
    if (_currentReservationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng tạo đặt bàn trước khi thêm món'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await _reservationRepository.addItemToReservation(
        reservationId: _currentReservationId!,
        itemId: item.itemId,
        quantity: 1,
      );
      
      // Reload reservation
      _currentReservation = await _reservationRepository.getReservationById(_currentReservationId!);
      setState(() {});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã thêm ${item.name}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updateItemQuantity(String itemId, int newQuantity) async {
    if (_currentReservationId == null) return;

    try {
      await _reservationRepository.updateItemQuantity(
        reservationId: _currentReservationId!,
        itemId: itemId,
        newQuantity: newQuantity,
      );
      
      // Reload reservation
      _currentReservation = await _reservationRepository.getReservationById(_currentReservationId!);
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Form đặt bàn
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Thông tin đặt bàn',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Chọn ngày
                  ListTile(
                    leading: const Icon(Icons.calendar_today, color: Colors.orange),
                    title: const Text('Ngày đặt'),
                    subtitle: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _currentReservationId == null ? _selectDate : null,
                  ),
                  const Divider(),
                  
                  // Chọn giờ
                  ListTile(
                    leading: const Icon(Icons.access_time, color: Colors.orange),
                    title: const Text('Giờ đặt'),
                    subtitle: Text(_selectedTime.format(context)),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _currentReservationId == null ? _selectTime : null,
                  ),
                  const Divider(),
                  
                  // Số khách
                  ListTile(
                    leading: const Icon(Icons.people, color: Colors.orange),
                    title: const Text('Số khách'),
                    subtitle: Text('$_numberOfGuests người'),
                    trailing: _currentReservationId == null
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: _numberOfGuests > 1
                                    ? () => setState(() => _numberOfGuests--)
                                    : null,
                              ),
                              Text('$_numberOfGuests'),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: _numberOfGuests < 20
                                    ? () => setState(() => _numberOfGuests++)
                                    : null,
                              ),
                            ],
                          )
                        : null,
                  ),
                  const Divider(),
                  
                  // Yêu cầu đặc biệt
                  TextField(
                    controller: _specialRequestsController,
                    enabled: _currentReservationId == null,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Yêu cầu đặc biệt',
                      hintText: 'Ví dụ: Bàn gần cửa sổ, ghế cho trẻ em...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Nút đặt bàn
                  if (_currentReservationId == null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _createReservation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'ĐẶT BÀN',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  
                  // Hiển thị trạng thái đặt bàn
                  if (_currentReservation != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Đã đặt bàn - ${_currentReservation!.getStatusText()}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Danh sách món đã đặt
          if (_currentReservation != null && _currentReservation!.orderItems.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Món đã đặt',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    ..._currentReservation!.orderItems.map((item) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.itemName,
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    '${_formatPrice(item.price)}đ x ${item.quantity}',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () => _updateItemQuantity(
                                    item.itemId,
                                    item.quantity - 1,
                                  ),
                                  iconSize: 20,
                                ),
                                Text('${item.quantity}'),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: () => _updateItemQuantity(
                                    item.itemId,
                                    item.quantity + 1,
                                  ),
                                  iconSize: 20,
                                ),
                              ],
                            ),
                            Text(
                              '${_formatPrice(item.total)}đ',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    
                    const Divider(),
                    
                    // Tổng tiền
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tạm tính:'),
                        Text('${_formatPrice(_currentReservation!.subtotal)}đ'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Phí phục vụ (10%):'),
                        Text('${_formatPrice(_currentReservation!.serviceCharge)}đ'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng cộng:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_formatPrice(_currentReservation!.total)}đ',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          // Thêm món (chỉ hiện khi đã đặt bàn)
          if (_currentReservationId != null) ...[
            const Text(
              'Thêm món',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            StreamBuilder<List<MenuItemModel>>(
              stream: _menuItemRepository.filterMenuItemsStream(isAvailable: true),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Không có món nào'),
                  );
                }
                
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    MenuItemModel item = snapshot.data![index];
                    return Card(
                      child: ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: item.imageUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    item.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(Icons.restaurant, color: Colors.grey);
                                    },
                                  ),
                                )
                              : const Icon(Icons.restaurant, color: Colors.grey),
                        ),
                        title: Text(item.name),
                        subtitle: Text(
                          '${_formatPrice(item.price)}đ',
                          style: const TextStyle(color: Colors.orange),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.add_circle, color: Colors.orange),
                          onPressed: () => _addMenuItem(item),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
