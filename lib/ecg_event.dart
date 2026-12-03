import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class EcgEvent {
  EcgEvent({
    required this.id,
    required this.type,
    required this.start,
    this.end,
    this.customTitle = '',
    this.comment = '',
  });

  final String id;
  final String type;
  final DateTime start;
  final DateTime? end;
  final String customTitle;
  final String comment;

  EcgEvent copyWith({
    String? type,
    DateTime? start,
    DateTime? end,
    bool clearEnd = false,
    String? customTitle,
    String? comment,
  }) => EcgEvent(
    id: id,
    type: type ?? this.type,
    start: start ?? this.start,
    end: clearEnd ? null : end ?? this.end,
    customTitle: customTitle ?? this.customTitle,
    comment: comment ?? this.comment,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'start': start.toIso8601String(),
    'end': end?.toIso8601String(),
    'customTitle': customTitle,
    'comment': comment,
  };

  factory EcgEvent.fromJson(Map<String, dynamic> json) => EcgEvent(
    id: json['id'] as String,
    type: json['type'] as String? ?? 'other',
    start: DateTime.parse(json['start'] as String),
    end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
    customTitle: json['customTitle'] as String? ?? '',
    comment: json['comment'] as String? ?? '',
  );

  static EcgEvent fromLegacy(String value, int index) {
    final lines = value.split('\n');
    final match = RegExp(
      r'^(\d{2})\.(\d{2})\.(\d{4}) (\d{2}):(\d{2})(?::(\d{2}))?',
    ).firstMatch(lines.first);
    final now = DateTime.now();
    final start = match == null
        ? now
        : DateTime(
            int.parse(match.group(3)!),
            int.parse(match.group(2)!),
            int.parse(match.group(1)!),
            int.parse(match.group(4)!),
            int.parse(match.group(5)!),
            int.tryParse(match.group(6) ?? '') ?? 0,
          );
    return EcgEvent(
      id: 'legacy-${start.microsecondsSinceEpoch}-$index',
      type: 'other',
      start: start,
      customTitle: lines.skip(1).join('\n').trim(),
    );
  }
}

class EventStore {
  static const _key = 'events';

  static Future<List<EcgEvent>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final events = <EcgEvent>[];
    var migrated = false;
    for (var i = 0; i < raw.length; i++) {
      try {
        final decoded = jsonDecode(raw[i]);
        if (decoded is Map<String, dynamic>) {
          events.add(EcgEvent.fromJson(decoded));
        } else {
          throw const FormatException();
        }
      } catch (_) {
        events.add(EcgEvent.fromLegacy(raw[i], i));
        migrated = true;
      }
    }
    events.sort((a, b) => b.start.compareTo(a.start));
    if (migrated) await save(events);
    return events;
  }

  static Future<void> save(List<EcgEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      events.map((event) => jsonEncode(event.toJson())).toList(),
    );
  }

  static Future<void> add(EcgEvent event) async {
    final events = await load();
    events.insert(0, event);
    await save(events);
  }
}
