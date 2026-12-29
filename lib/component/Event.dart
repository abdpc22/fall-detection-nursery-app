import 'package:cloud_firestore/cloud_firestore.dart';

/// How often an event repeats. [key] is what gets stored in Firestore.
enum Repeat {
  none('none', 'One Time Event'),
  daily('daily', 'Daily'),
  weekly('weekly', 'Weekly'),
  monthly('monthly', 'Monthly'),
  yearly('yearly', 'Yearly');

  const Repeat(this.key, this.label);
  final String key;
  final String label;

  static Repeat fromKey(String? key) =>
      values.firstWhere((r) => r.key == key, orElse: () => Repeat.none);
}

/// One calendar entry (one occurrence – a repeating event is many documents
/// that share the same [seriesId]).
///
/// events/{eventId}
///   title, description, location
///   startTime, endTime      – Timestamps
///   patientId               – whose calendar it is on
///   createdBy               – uid of whoever created it (doctor, patient...)
///   repeat                  – Repeat.key
///   reminderMinutes         – how long before startTime to remind
///   seriesId                – shared by all occurrences of a repeating event
class Event {
  final String? id; // null until saved
  final String title;
  final String description;
  final String location;
  final DateTime startTime;
  final DateTime endTime;
  final String patientId;
  final String createdBy;
  final Repeat repeat;
  final int reminderMinutes;
  final String? seriesId;

  const Event({
    this.id,
    required this.title,
    this.description = '',
    this.location = '',
    required this.startTime,
    required this.endTime,
    required this.patientId,
    required this.createdBy,
    this.repeat = Repeat.none,
    this.reminderMinutes = 1,
    this.seriesId,
  });

  factory Event.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Event(
      id: doc.id,
      title: d['title'] ?? '',
      description: d['description'] ?? '',
      location: d['location'] ?? '',
      startTime: (d['startTime'] as Timestamp).toDate(),
      endTime: (d['endTime'] as Timestamp).toDate(),
      patientId: d['patientId'] ?? '',
      createdBy: d['createdBy'] ?? '',
      repeat: Repeat.fromKey(d['repeat']),
      reminderMinutes: d['reminderMinutes'] ?? 1,
      seriesId: d['seriesId'],
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'location': location,
        'startTime': Timestamp.fromDate(startTime),
        'endTime': Timestamp.fromDate(endTime),
        'patientId': patientId,
        'createdBy': createdBy,
        'repeat': repeat.key,
        'reminderMinutes': reminderMinutes,
        'seriesId': seriesId,
      };

  Event copyWith({
    String? title,
    String? description,
    String? location,
    DateTime? startTime,
    DateTime? endTime,
    int? reminderMinutes,
    String? seriesId,
  }) =>
      Event(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        location: location ?? this.location,
        startTime: startTime ?? this.startTime,
        endTime: endTime ?? this.endTime,
        patientId: patientId,
        createdBy: createdBy,
        repeat: repeat,
        reminderMinutes: reminderMinutes ?? this.reminderMinutes,
        seriesId: seriesId ?? this.seriesId,
      );
}
