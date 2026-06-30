class TransactionModel {
  final String id;
  final double amount;
  final String type;
  final DateTime timestamp;
  final String? description;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.timestamp,
    this.description,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'].toString(),
      amount: (json['amount'] as num).toDouble(),
      type: json['type'] ?? 'UNKNOWN',
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : DateTime.now(),
      description: json['description'],
    );
  }
}
