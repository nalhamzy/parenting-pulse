import 'package:equatable/equatable.dart';

/// A developmental milestone. Can be a preset (from catalog) or custom.
class Milestone extends Equatable {
  final String id;
  final String childId;
  final String title;
  final String? category;    // Motor, Language, Social, Cognitive, Custom
  final int? typicalAgeMonths; // expected age in months (from catalog)
  final DateTime? achievedAt;  // null = not yet achieved
  final String? photoNote;     // placeholder for future photo support
  final String? note;

  const Milestone({
    required this.id,
    required this.childId,
    required this.title,
    this.category,
    this.typicalAgeMonths,
    this.achievedAt,
    this.photoNote,
    this.note,
  });

  bool get achieved => achievedAt != null;

  Milestone copyWith({
    String? title,
    String? category,
    int? typicalAgeMonths,
    DateTime? achievedAt,
    bool clearAchievedAt = false,
    String? note,
  }) =>
      Milestone(
        id: id,
        childId: childId,
        title: title ?? this.title,
        category: category ?? this.category,
        typicalAgeMonths: typicalAgeMonths ?? this.typicalAgeMonths,
        achievedAt: clearAchievedAt ? null : (achievedAt ?? this.achievedAt),
        photoNote: photoNote,
        note: note ?? this.note,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'title': title,
        'category': category,
        'typicalAgeMonths': typicalAgeMonths,
        'achievedAt': achievedAt?.toIso8601String(),
        'photoNote': photoNote,
        'note': note,
      };

  factory Milestone.fromJson(Map<String, dynamic> j) => Milestone(
        id: j['id'] as String,
        childId: j['childId'] as String,
        title: j['title'] as String,
        category: j['category'] as String?,
        typicalAgeMonths: j['typicalAgeMonths'] as int?,
        achievedAt: j['achievedAt'] != null
            ? DateTime.parse(j['achievedAt'] as String)
            : null,
        photoNote: j['photoNote'] as String?,
        note: j['note'] as String?,
      );

  @override
  List<Object?> get props =>
      [id, childId, title, category, typicalAgeMonths, achievedAt, note];
}
