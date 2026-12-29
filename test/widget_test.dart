import 'package:flutter_test/flutter_test.dart';
import 'package:senior/component/Event.dart';
import 'package:senior/Services/event/event_service.dart';
import 'package:senior/utils/helpers.dart';

Event _event(Repeat repeat, DateTime start) => Event(
      title: 't',
      startTime: start,
      endTime: start.add(const Duration(hours: 1)),
      patientId: 'p',
      createdBy: 'c',
      repeat: repeat,
    );

void main() {
  group('EventService.generateOccurrences', () {
    test('one-time event gives exactly one occurrence', () {
      final r = EventService.generateOccurrences(_event(Repeat.none, DateTime(2030, 1, 5, 9)));
      expect(r, hasLength(1));
    });

    test('daily repeats for the horizon, keeping the time of day and duration', () {
      final r = EventService.generateOccurrences(
        _event(Repeat.daily, DateTime(2030, 3, 9, 9, 30)),
        seriesId: 's',
        horizon: const Duration(days: 10),
      );
      expect(r, hasLength(11)); // day 0 .. day 10
      expect(r.every((e) => e.startTime.hour == 9 && e.startTime.minute == 30), isTrue);
      expect(r.every((e) => e.endTime.difference(e.startTime) == const Duration(hours: 1)), isTrue);
      expect(r.every((e) => e.seriesId == 's'), isTrue);
    });

    test('weekly steps 7 days', () {
      final r = EventService.generateOccurrences(
        _event(Repeat.weekly, DateTime(2030, 1, 1, 8)),
        horizon: const Duration(days: 21),
      );
      expect(r.map((e) => e.startTime.day), [1, 8, 15, 22]);
    });

    test('monthly on the 31st clamps to short months without drifting', () {
      final r = EventService.generateOccurrences(
        _event(Repeat.monthly, DateTime(2031, 1, 31, 8)),
        horizon: const Duration(days: 130),
      );
      expect(r.map((e) => e.startTime.day), [31, 28, 31, 30, 31]);
    });

    test('yearly on 29 Feb falls back to 28 Feb in non-leap years', () {
      final r = EventService.generateOccurrences(
        _event(Repeat.yearly, DateTime(2032, 2, 29, 8)),
        horizon: const Duration(days: 365 * 4 + 2),
      );
      expect(r.map((e) => e.startTime.day), [29, 28, 28, 28, 29]);
    });
  });

  test('chunked splits a list into pieces of the given size', () {
    expect(chunked([1, 2, 3, 4, 5], 2).toList(), [
      [1, 2],
      [3, 4],
      [5],
    ]);
    expect(chunked(<int>[], 30).toList(), isEmpty);
  });
}
