/// Модель замера физических показателей ребёнка
class Measurement {
  final String id;
  final DateTime date;
  final double height; // рост в см
  final double weight; // вес в кг
  final double headCircumference; // обхват головы в см

  Measurement({
    required this.id,
    required this.date,
    required this.height,
    required this.weight,
    required this.headCircumference,
  });

  /// Преобразование в JSON для сохранения
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'height': height,
      'weight': weight,
      'headCircumference': headCircumference,
    };
  }

  /// Создание из JSON
  factory Measurement.fromJson(Map<String, dynamic> json) {
    return Measurement(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      height: (json['height'] as num).toDouble(),
      weight: (json['weight'] as num).toDouble(),
      headCircumference: (json['headCircumference'] as num).toDouble(),
    );
  }

  /// Создание копии с изменёнными полями
  Measurement copyWith({
    String? id,
    DateTime? date,
    double? height,
    double? weight,
    double? headCircumference,
  }) {
    return Measurement(
      id: id ?? this.id,
      date: date ?? this.date,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      headCircumference: headCircumference ?? this.headCircumference,
    );
  }

  @override
  String toString() {
    return 'Measurement(id: $id, date: $date, height: $height, weight: $weight, headCircumference: $headCircumference)';
  }
}
