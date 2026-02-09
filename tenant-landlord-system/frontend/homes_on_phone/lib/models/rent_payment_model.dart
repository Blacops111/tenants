class RentPaymentModel {
  final String id;
  final String tenancyId;
  final double amount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final String status; // 'Pending', 'Paid', 'Overdue'
  final String? paymentMethod;
  final String? transactionId;
  final DateTime createdAt;
  final DateTime updatedAt;

  RentPaymentModel({
    required this.id,
    required this.tenancyId,
    required this.amount,
    required this.dueDate,
    this.paidDate,
    required this.status,
    this.paymentMethod,
    this.transactionId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RentPaymentModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'];
    return RentPaymentModel(
      id: rawId?.toString() ?? '',
      tenancyId: json['tenancyId']?.toString() ?? '',
      amount: (json['amount'] as num).toDouble(),
      dueDate: DateTime.parse(json['dueDate']),
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
      status: json['status']?.toString() ?? '',
      paymentMethod: json['paymentMethod'],
      transactionId: json['transactionId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenancyId': tenancyId,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'status': status,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
