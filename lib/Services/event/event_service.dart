import 'package:cloud_firestore/cloud_firestore.dart';
import '../../component/Event.dart';
import '../../config/app_config.dart';
import '../../utils/helpers.dart';

/// Reads and writes the `events` collection.
class EventService {
  EventService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _events => _db.collection('events');

  /// Events of the given patients that START between [from] (inclusive) and
  /// [to] (exclusive). Loading one month at a time (instead of every event
  /// ever created) keeps the calendar fast.
  ///
  /// Needs the composite index  events(patientId ASC, startTime ASC)
  /// – see firestore.indexes.json.
  Future<List<Event>> getEvents({
    required List<String> patientIds,
    required DateTime from,
    required DateTime to,
  }) async {
    if (patientIds.isEmpty) return [];
    final snaps = await Future.wait(
      chunked(patientIds, AppConfig.firestoreWhereInLimit).map(
        (ids) => _events
            .where('patientId', whereIn: ids)
            .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
            .where('startTime', isLessThan: Timestamp.fromDate(to))
            .get(),
      ),
    );
    return [
      for (final snap in snaps) ...snap.docs.map(Event.fromDoc),
    ]..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  /// Saves [event]. A repeating event is expanded into one document per
  /// occurrence (up to [AppConfig.recurrenceHorizon]) written in batches.
  Future<void> createEvent(Event event) async {
    final seriesId = event.repeat == Repeat.none ? null : _events.doc().id;
    final occurrences = generateOccurrences(event, seriesId: seriesId);
    await commitInBatches(_db, occurrences, (batch, e) => batch.set(_events.doc(), e.toMap()));
  }

  /// Changes a single occurrence.
  Future<void> updateEvent(Event event) => _events.doc(event.id).update(event.toMap());

  /// Deletes [event]; with [includeFollowing] also every later occurrence of
  /// the same series. Needs the index events(seriesId ASC, startTime ASC).
  Future<void> deleteEvent(Event event, {bool includeFollowing = false}) async {
    if (!includeFollowing || event.seriesId == null) {
      await _events.doc(event.id).delete();
      return;
    }
    final snap = await _events
        .where('seriesId', isEqualTo: event.seriesId)
        .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(event.startTime))
        .get();
    await commitInBatches(_db, snap.docs, (batch, doc) => batch.delete(doc.reference));
  }

  /// Expands a (possibly repeating) event into its occurrences.
  /// Pure function – no Firestore access, so it is easy to unit test.
  static List<Event> generateOccurrences(
    Event event, {
    String? seriesId,
    Duration horizon = AppConfig.recurrenceHorizon,
  }) {
    final duration = event.endTime.difference(event.startTime);
    final last = event.startTime.add(horizon);
    final result = <Event>[];

    // Occurrence n is computed from the ORIGINAL start (not from the previous
    // occurrence) so e.g. "monthly on the 31st" doesn't drift to the 28th.
    for (var n = 0;; n++) {
      final start = _shift(event.startTime, event.repeat, n);
      if (n > 0 && start.isAfter(last)) break;
      result.add(Event(
        title: event.title,
        description: event.description,
        location: event.location,
        startTime: start,
        endTime: start.add(duration),
        patientId: event.patientId,
        createdBy: event.createdBy,
        repeat: event.repeat,
        reminderMinutes: event.reminderMinutes,
        seriesId: seriesId,
      ));
      if (event.repeat == Repeat.none) break;
    }
    return result;
  }

  /// [base] moved forward by [n] repeat steps, keeping the wall-clock time.
  static DateTime _shift(DateTime base, Repeat repeat, int n) {
    DateTime at(int year, int month, int day) =>
        DateTime(year, month, day, base.hour, base.minute);
    switch (repeat) {
      case Repeat.none:
        return base;
      case Repeat.daily:
        return at(base.year, base.month, base.day + n);
      case Repeat.weekly:
        return at(base.year, base.month, base.day + 7 * n);
      case Repeat.monthly:
        final month = base.month - 1 + n;
        final year = base.year + month ~/ 12;
        final m = month % 12 + 1;
        final lastDay = DateTime(year, m + 1, 0).day; // clamp 31st -> 30th/28th
        return at(year, m, base.day > lastDay ? lastDay : base.day);
      case Repeat.yearly:
        final lastDay = DateTime(base.year + n, base.month + 1, 0).day;
        return at(base.year + n, base.month, base.day > lastDay ? lastDay : base.day);
    }
  }
}
