class DealerTransaction {
  final int? id;
  final int motorId;
  final String type;
  final int amount;
  final String date;
  final String note;

  const DealerTransaction({this.id, required this.motorId, required this.type,
    required this.amount, required this.date, this.note = ''});

  Map<String, Object?> toMap() => {
    'id': id, 'motor_id': motorId, 'type': type,
    'amount': amount, 'date': date, 'note': note,
  };

  factory DealerTransaction.fromMap(Map<String, Object?> map) =>
      DealerTransaction(id: map['id'] as int?,
        motorId: map['motor_id'] as int, type: map['type'] as String,
        amount: map['amount'] as int, date: map['date'] as String,
        note: map['note'] as String? ?? '');
}
