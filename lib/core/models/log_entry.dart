import 'package:equatable/equatable.dart';

enum LogKind {
  mood,        // how the child felt
  meal,
  sleep,
  screen,
  activity,
  note,
  winWithParent, // connection moments
  reflection,    // parent evening reflection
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
  // Evening reflection fields (nullable — additive, no migration needed)
  final String? win;        // one-line parenting win
  final String? challenge;  // one-line challenge noted

  const LogEntry({
    required this.id,
    required this.childId,
    required this.at,
    required this.kind,
    this.rating,
    this.minutes,
    this.label,
    this.note,
    this.win,
    this.challenge,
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
        'win': win,
        'challenge': challenge,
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
        win: j['win'] as String?,
        challenge: j['challenge'] as String?,
      );

  @override
  List<Object?> get props =>
      [id, childId, at, kind, rating, minutes, label, note, win, challenge];
}
