class Bill {
  final String reference;
  final String serviceName;
  final double amount;
  final DateTime date;
  bool isSelected;

  Bill({
    required this.reference,
    required this.serviceName,
    required this.amount,
    required this.date,
    this.isSelected = false,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      reference: json['reference'] ?? '',
      serviceName: json['serviceName'] ?? '',
      amount: (json['amount'] as num).toDouble(),
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
    );
  }
}
