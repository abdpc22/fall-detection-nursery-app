import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../component/Event.dart';
import '../../models/app_user.dart';
import '../../utils/helpers.dart';

/// ONE-TIME conversion of the old Firestore layout to the new one.
///
/// How to run it (once, then remove the call again):
///   1. In lib/main.dart uncomment the `SchemaMigration(...).run()` line.
///   2. Start the app once while online and check the debug console.
///   3. Comment it out again.
/// It is safe to run twice – already converted documents are skipped.
///
/// users
///   assignedDoctor (patient)  -> doctorId / caretakerId (patient), depending on
///                                whether that user is a doctor or caretaker
///   supervising (doctor/CT)   -> removed (derived by query from the patients)
///   degree                    -> degrees
///   null placeholder fields   -> removed
/// events
///   Title/Description/Location/userUid -> title/description/location/patientId
///   Date, Repetition, Reminder         -> removed / repeat / reminderMinutes
///   (old repeating events had no seriesId, so each is treated as a single
///    event; "delete all future" only works for newly created series)
class SchemaMigration {
  SchemaMigration(this._db);
  final FirebaseFirestore _db;

  Future<void> run() async {
    debugPrint('Migration: users...');
    await _migrateUsers();
    debugPrint('Migration: events...');
    await _migrateEvents();
    debugPrint('Migration finished.');
  }

  Future<void> _migrateUsers() async {
    final snap = await _db.collection('users').get();
    final byId = {for (final d in snap.docs) d.id: d};
    final roleOf = {for (final d in snap.docs) d.id: d.data()['role'] as String?};
    final updates = <DocumentReference, Map<String, dynamic>>{};

    for (final doc in snap.docs) {
      final d = doc.data();
      final changes = <String, dynamic>{};

      // old patient -> provider link
      final assigned = d['assignedDoctor'];
      if (assigned is String) {
        final field = roleOf[assigned] == Roles.caretaker ? 'caretakerId' : 'doctorId';
        changes[field] = assigned;
      }
      if (d.containsKey('assignedDoctor')) changes['assignedDoctor'] = FieldValue.delete();

      // old provider -> patients link (only used to fill in anything missing)
      final supervising = d['supervising'];
      if (supervising != null) {
        final ids = supervising is String ? [supervising] : List<String>.from(supervising);
        final field = d['role'] == Roles.caretaker ? 'caretakerId' : 'doctorId';
        for (final patientId in ids) {
          final patientDoc = byId[patientId];
          if (patientDoc != null && patientDoc.data()[field] == null) {
            updates.putIfAbsent(patientDoc.reference, () => {})[field] = doc.id;
          }
        }
        changes['supervising'] = FieldValue.delete();
      }

      if (d.containsKey('degree')) {
        changes['degrees'] = d['degree'] ?? <String>[];
        changes['degree'] = FieldValue.delete();
      }
      if (d.containsKey('medicine')) changes['medicine'] = FieldValue.delete();

      // drop null placeholders such as `about: null`
      for (final e in d.entries) {
        if (e.value == null) {
          changes[e.key] = FieldValue.delete();
        }
      }
      if (changes.isNotEmpty) updates.putIfAbsent(doc.reference, () => {}).addAll(changes);
    }
    await _commit(updates);
  }

  Future<void> _migrateEvents() async {
    final snap = await _db.collection('events').get();
    final updates = <DocumentReference, Map<String, dynamic>>{};

    for (final doc in snap.docs) {
      final d = doc.data();
      if (!d.containsKey('Title') && !d.containsKey('userUid')) continue; // already new

      final reminder = RegExp(r'\d+').firstMatch('${d['Reminder'] ?? ''}')?.group(0);
      final repetition = '${d['Repetition'] ?? ''}'.toLowerCase();
      updates[doc.reference] = {
        'title': d['Title'] ?? d['title'] ?? '',
        'description': d['Description'] ?? d['description'] ?? '',
        'location': d['Location'] ?? d['location'] ?? '',
        'patientId': d['userUid'] ?? d['patientId'],
        'createdBy': d['userUid'] ?? '',
        'repeat': Repeat.values.any((r) => r.key == repetition) ? repetition : 'none',
        'reminderMinutes': int.tryParse(reminder ?? '') ?? 1,
        for (final old in ['Title', 'Description', 'Location', 'userUid', 'Date', 'Repetition', 'Reminder'])
          old: FieldValue.delete(),
      };
    }
    await _commit(updates);
  }

  Future<void> _commit(Map<DocumentReference, Map<String, dynamic>> updates) async {
    await commitInBatches(_db, updates.entries.toList(), (batch, e) => batch.update(e.key, e.value));
    debugPrint('  updated ${updates.length} documents');
  }
}
