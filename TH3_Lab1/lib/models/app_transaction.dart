class AppTransaction {
  final String id;
  final double amount;
  final String category;
  final String description;
  final DateTime date;

  AppTransaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory AppTransaction.fromFirestore(String id, Map<String, dynamic> data) {
    return AppTransaction(
      id: id,
      amount: (data['amount'] as num).toDouble(),
      category: (data['category'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      date: DateTime.parse(data['date'] as String),
    );
  }
}
