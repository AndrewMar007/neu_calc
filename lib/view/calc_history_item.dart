class HistoryItem {
  final int id;
  final String expression;
  final String result;
  final int createdAt;

  HistoryItem({
    required this.id,
    required this.expression,
    required this.result,
    required this.createdAt,
  });

  factory HistoryItem.fromMap(Map<String, Object?> map) => HistoryItem(
        id: map['id'] as int,
        expression: map['expression'] as String,
        result: map['result'] as String,
        createdAt: map['created_at'] as int,
      );
}