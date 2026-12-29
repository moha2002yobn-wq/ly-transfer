class Transaction {
  final String id;
  final String recipientName;
  final String recipientIban;
  final double amount;
  final String? note;
  final DateTime date;

  const Transaction({
    required this.id,
    required this.recipientName,
    required this.recipientIban,
    required this.amount,
    this.note,
    required this.date,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      recipientIban: json['recipientIban'] as String,
      recipientName: json['recipientName'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipientIban': recipientIban,
      'recipientName': recipientName,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
    };
  }
}
