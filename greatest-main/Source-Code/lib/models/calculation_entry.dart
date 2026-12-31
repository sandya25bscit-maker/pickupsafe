/// Core data model for saved calculation entries.
class CalculationEntry {
  final String id;
  final String title;
  final Map<String, double> inputValues;
  final double resultValue;
  final DateTime createdAt;

  const CalculationEntry({
    required this.id,
    required this.title,
    required this.inputValues,
    required this.resultValue,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'inputValues': inputValues,
      'resultValue': resultValue,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory CalculationEntry.fromMap(Map<String, dynamic> map) {
    final rawInputs = map['inputValues'] as Map<String, dynamic>? ?? {};
    return CalculationEntry(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      inputValues: rawInputs.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
      resultValue: (map['resultValue'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
