import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../config/app_config.dart';

/// Splits [list] into consecutive pieces of at most [size] items.
/// Used for Firestore limits (`whereIn` = 30 ids, write batch = 500 ops).
Iterable<List<T>> chunked<T>(List<T> list, int size) sync* {
  for (var i = 0; i < list.length; i += size) {
    yield list.sublist(i, min(i + size, list.length));
  }
}

/// Applies [apply] to every item inside write batches that stay under
/// Firestore's 500-operation limit, committing one batch at a time.
Future<void> commitInBatches<T>(
  FirebaseFirestore db,
  List<T> items,
  void Function(WriteBatch batch, T item) apply,
) async {
  for (final group in chunked(items, AppConfig.firestoreBatchLimit)) {
    final batch = db.batch();
    for (final item in group) {
      apply(batch, item);
    }
    await batch.commit();
  }
}

/// Centered spinner used while a screen loads.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

/// Shows a short message at the bottom of the screen.
void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
