import 'package:equatable/equatable.dart';

enum LogKind {
  mood,        // how the child felt
  meal,
  sleep,
  screen,
  activity,
  note,
  winWithParent, // connection moments
}

class LogEntry extends Equatable {
  final String id;
  final String childId;
  final DateTime at;
  final LogKind kind;
  final int? rating;        // 1..5 for mood/quality
  final int? minutes;       // for sleep, screen, activity
  final String? label;      // short tag e.g. "Park", "Tantrum"
  final String? note;       // freeform

  const LogEntry({
    required this.id,
    required this.childId,
    required this.at,
    required this.kind,
    this.rating,
    this.minutes,
    this.label,
    this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'childId': childId,
        'at': at.toIso8601String(),
        'kind': kind.name,
        'rating': rating,
        'minutes': minutes,
        'label': label,
        'note': note,
      };

  factory LogEntry.fromJson(Map<String, dynamic> j) => LogEntry(
        id: j['id'] as String,
        childId: j['childId'] as String,
        at: DateTime.parse(j['at'] as String),
        kind: LogKind.values.firstWhere(
          (k) => k.name == j['kind'],
          orElse: () => LogKind.note,
        ),
        rating: j['rating'] as int?,
        minutes: j['minutes'] as int?,
        label: j['label'] as String?,
        note: j['note'] as String?,
      );

  @override
  List<Object?> get props => [id, childId, at, kind, rating, minutes, label, note];
}
