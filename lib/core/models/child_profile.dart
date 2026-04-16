import 'package:equatable/equatable.dart';

class ChildProfile extends Equatable {
  final String id;
  final String name;
  final DateTime birthDate;
  final String emoji;      // avatar icon
  final int colorIndex;    // palette index

  const ChildProfile({
    required this.id,
    required this.name,
    required this.birthDate,
    this.emoji = '🧒',
    this.colorIndex = 0,
  });

  int get ageInMonths {
    final now = DateTime.now();
    var months = (now.year - birthDate.year) * 12 + (now.month - birthDate.month);
    if (now.day < birthDate.day) months -= 1;
    return months.clamp(0, 12 * 25);
  }

  String get ageLabel {
    final m = ageInMonths;
    if (m < 24) return '$m mo';
    final y = m ~/ 12;
    final rem = m % 12;
    return rem == 0 ? '$y yr' : '$y yr $rem mo';
  }

  ChildProfile copyWith({
    String? name,
    DateTime? birthDate,
    String? emoji,
    int? colorIndex,
  }) =>
      ChildProfile(
        id: id,
        name: name ?? this.name,
        birthDate: birthDate ?? this.birthDate,
        emoji: emoji ?? this.emoji,
        colorIndex: colorIndex ?? this.colorIndex,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'birthDate': birthDate.toIso8601String(),
        'emoji': emoji,
        'colorIndex': colorIndex,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> j) => ChildProfile(
        id: j['id'] as String,
        name: j['name'] as String,
        birthDate: DateTime.parse(j['birthDate'] as String),
        emoji: j['emoji'] as String? ?? '🧒',
        colorIndex: j['colorIndex'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [id, name, birthDate, emoji, colorIndex];
}
