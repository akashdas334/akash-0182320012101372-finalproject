class Expense {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final String category;
  final DateTime occurredOn;
  final String? note;

  Expense({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.category,
    required this.occurredOn,
    this.note,
  });

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      occurredOn: DateTime.parse(map['occurred_on'] as String),
      note: map['note'] as String?,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'user_id': userId,
      'title': title,
      'amount': amount,
      'category': category,
      'occurred_on': occurredOn.toIso8601String().substring(0, 10),
      'note': note,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'occurred_on': occurredOn.toIso8601String().substring(0, 10),
      'note': note,
    };
  }
}
