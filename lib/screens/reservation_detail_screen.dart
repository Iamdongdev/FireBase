import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';

class ReservationDetailScreen extends StatefulWidget {
  final ReservationModel reservation;

  const ReservationDetailScreen({
    super.key,
    required this.reservation,
  });

  @override
  State<ReservationDetailScreen> createState() => _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  final ReservationRepository _reservationRepository = ReservationRepository();
  final CustomerRepository _customerRepository = CustomerRepository();
  
  late ReservationModel _reservation;
  int _customerLoyaltyPoints = 0;
  bool _isLoading = false;
  String? _selectedPaymentMethod;

  @override
  void initState() {
    super.initState();
    _reservation = widget.reservation;
    _loadCustomerPoints();
  }

  Future<void> _loadCustomerPoints() async {
    try {
      CustomerModel? customer = await _customerRepository.getCustomerById(
        _reservation.customerId,
      );
      if (customer != null && mounted) {
        setState(() {
          _customerLoyaltyPoints = customer.loyaltyPoints;
        });
      }
    } catch (e) {
      debugPrint('Error loading customer: $e');
    }
  }

  Future<void> _reloadReservation() async {
    try {
      ReservationModel? updated = await _reservationRepository.getReservationById(
        _reservation.reservationId,
      );
      if (updated != null && mounted) {
        setState(() {
          _reservation = updated;
        });
      }
    } catch (e) {
      debugPrint('Error reloading reservation: $e');
    }
  }

  Future<void> _processPayment() async {
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn phương thức thanh toán'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _reservationRepository.payReservation(
        reservationId: _reservation.reservationId,
        paymentMethod: _selectedPaymentMethod!,
      );

      await _reloadReservation();
      await _loadCustomerPoints();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thanh toán thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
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

  void _showPaymentDialog() {
    // Tính discount từ loyalty points
    double maxDiscount = _reservation.total * 0.5; // Max 50%
    double discountFromPoints = _customerLoyaltyPoints * 1000.0;
    double actualDiscount = discountFromPoints > maxDiscount 
        ? maxDiscount 
        : discountFromPoints;
    double finalTotal = _reservation.total - actualDiscount;
    if (finalTotal < 0) finalTotal = 0;
    int pointsUsed = (actualDiscount / 1000).floor();
    int newPoints = (finalTotal * 0.01).floor();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Thanh toán'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thông tin tổng tiền
                  _buildInfoRow('Tạm tính:', '${_formatPrice(_reservation.subtotal)}đ'),
                  _buildInfoRow('Phí phục vụ:', '${_formatPrice(_reservation.serviceCharge)}đ'),
                  const Divider(),
                  _buildInfoRow('Tổng:', '${_formatPrice(_reservation.total)}đ', bold: true),
                  
                  const SizedBox(height: 16),
                  
                  // Loyalty points
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber),
                            const SizedBox(width: 8),
                            Text(
                              'Điểm tích lũy: $_customerLoyaltyPoints',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        if (_customerLoyaltyPoints > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Sử dụng $pointsUsed điểm = Giảm ${_formatPrice(actualDiscount)}đ',
                            style: const TextStyle(color: Colors.green),
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  _buildInfoRow('Giảm giá:', '-${_formatPrice(actualDiscount)}đ', color: Colors.green),
                  const Divider(),
                  _buildInfoRow(
                    'Thành tiền:', 
                    '${_formatPrice(finalTotal)}đ', 
                    bold: true, 
                    color: Colors.orange,
                    fontSize: 18,
                  ),
                  
                  const SizedBox(height: 8),
                  Text(
                    'Tích lũy được: +$newPoints điểm',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  const Text(
                    'Phương thức thanh toán:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  // Payment methods
                  _buildPaymentOption('cash', 'Tiền mặt', Icons.money, setDialogState),
                  _buildPaymentOption('card', 'Thẻ ngân hàng', Icons.credit_card, setDialogState),
                  _buildPaymentOption('online', 'Chuyển khoản', Icons.phone_android, setDialogState),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: _isLoading 
                    ? null 
                    : () {
                        Navigator.pop(context);
                        _processPayment();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Thanh toán', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaymentOption(
    String value, 
    String label, 
    IconData icon, 
    StateSetter setDialogState,
  ) {
    bool isSelected = _selectedPaymentMethod == value;
    return GestureDetector(
      onTap: () {
        setDialogState(() {
          _selectedPaymentMethod = value;
        });
        setState(() {});
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? Colors.orange.shade50 : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.orange : Colors.grey,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.orange : null,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label, 
    String value, {
    bool bold = false,
    Color? color,
    double fontSize = 14,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              color: color,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'seated':
        return Colors.green;
      case 'completed':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      case 'no_show':
        return Colors.black54;
      default:
        return Colors.grey;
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
    DateTime reservationDate = _reservation.reservationDate.toDate();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết đặt bàn'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Trạng thái
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getStatusColor(_reservation.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _getStatusColor(_reservation.status),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info,
                    color: _getStatusColor(_reservation.status),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Trạng thái: ${_reservation.getStatusText()}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(_reservation.status),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Thông tin đặt bàn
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
                    _buildDetailRow(
                      Icons.calendar_today,
                      'Ngày',
                      DateFormat('dd/MM/yyyy').format(reservationDate),
                    ),
                    _buildDetailRow(
                      Icons.access_time,
                      'Giờ',
                      DateFormat('HH:mm').format(reservationDate),
                    ),
                    _buildDetailRow(
                      Icons.people,
                      'Số khách',
                      '${_reservation.numberOfGuests} người',
                    ),
                    if (_reservation.tableNumber != null)
                      _buildDetailRow(
                        Icons.table_bar,
                        'Số bàn',
                        _reservation.tableNumber!,
                      ),
                    if (_reservation.specialRequests != null &&
                        _reservation.specialRequests!.isNotEmpty)
                      _buildDetailRow(
                        Icons.note,
                        'Yêu cầu',
                        _reservation.specialRequests!,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Loyalty Points
            Card(
              color: Colors.amber.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 30),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Điểm tích lũy hiện có',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '$_customerLoyaltyPoints điểm',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '= ${_formatPrice(_customerLoyaltyPoints * 1000.0)}đ',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Danh sách món đã đặt
            if (_reservation.orderItems.isNotEmpty) ...[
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
                      ..._reservation.orderItems.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  item.itemName,
                                  style: const TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'x${item.quantity}',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${_formatPrice(item.total)}đ',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(),
                      _buildPriceRow('Tạm tính:', _reservation.subtotal),
                      _buildPriceRow('Phí phục vụ (10%):', _reservation.serviceCharge),
                      if (_reservation.discount > 0)
                        _buildPriceRow(
                          'Giảm giá:',
                          -_reservation.discount,
                          color: Colors.green,
                        ),
                      const Divider(),
                      _buildPriceRow(
                        'Tổng cộng:',
                        _reservation.total,
                        bold: true,
                        fontSize: 18,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 16),

            // Thông tin thanh toán
            if (_reservation.paymentStatus == 'paid')
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Đã thanh toán',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Phương thức: ${_getPaymentMethodText(_reservation.paymentMethod)}',
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
      
      // Nút thanh toán
      bottomNavigationBar: _reservation.status == 'seated' &&
              _reservation.paymentStatus != 'paid'
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _showPaymentDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.payment, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(
                            'THANH TOÁN ${_formatPrice(_reservation.total)}đ',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
              ),
            )
          : null,
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: TextStyle(color: Colors.grey.shade600),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(
    String label,
    double value, {
    bool bold = false,
    double fontSize = 14,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: fontSize,
            ),
          ),
          Text(
            '${value < 0 ? "-" : ""}${_formatPrice(value.abs())}đ',
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: fontSize,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getPaymentMethodText(String? method) {
    switch (method) {
      case 'cash':
        return 'Tiền mặt';
      case 'card':
        return 'Thẻ ngân hàng';
      case 'online':
        return 'Chuyển khoản';
      default:
        return 'Chưa xác định';
    }
  }
}
