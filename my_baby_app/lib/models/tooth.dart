/// Модель зуба
class Tooth {
  final String id;
  final String name; // название зуба
  final String position; // позиция (например, "верх-1", "низ-3")
  final int positionNumber; // номер позиции для отображения
  final bool isUpper; // верхняя челюсть?
  final bool isErupted; // прорезался ли зуб
  final DateTime? dateErupted; // дата прорезывания
  final String? notes; // заметки о симптомах

  Tooth({
    required this.id,
    required this.name,
    required this.position,
    required this.positionNumber,
    required this.isUpper,
    this.isErupted = false,
    this.dateErupted,
    this.notes,
  });

  /// Преобразование в JSON для сохранения
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'position': position,
      'positionNumber': positionNumber,
      'isUpper': isUpper,
      'isErupted': isErupted,
      'dateErupted': dateErupted?.toIso8601String(),
      'notes': notes,
    };
  }

  /// Создание из JSON
  factory Tooth.fromJson(Map<String, dynamic> json) {
    return Tooth(
      id: json['id'] as String,
      name: json['name'] as String,
      position: json['position'] as String,
      positionNumber: json['positionNumber'] as int,
      isUpper: json['isUpper'] as bool,
      isErupted: json['isErupted'] as bool? ?? false,
      dateErupted: json['dateErupted'] != null
          ? DateTime.parse(json['dateErupted'] as String)
          : null,
      notes: json['notes'] as String?,
    );
  }

  /// Создание копии с изменёнными полями
  Tooth copyWith({
    String? id,
    String? name,
    String? position,
    int? positionNumber,
    bool? isUpper,
    bool? isErupted,
    DateTime? dateErupted,
    String? notes,
  }) {
    return Tooth(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      positionNumber: positionNumber ?? this.positionNumber,
      isUpper: isUpper ?? this.isUpper,
      isErupted: isErupted ?? this.isErupted,
      dateErupted: dateErupted ?? this.dateErupted,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'Tooth(id: $id, name: $name, position: $position, isErupted: $isErupted)';
  }
}
