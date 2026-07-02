import 'package:flutter_test/flutter_test.dart';
import 'package:obtainium/providers/logs_provider.dart';

void main() {
  group('getWhereDates', () {
    test('returns null when no dates provided', () {
      var result = getWhereDates();
      expect(result.key, null);
      expect(result.value, null);
    });

    test('returns before clause when before is provided', () {
      var before = DateTime(2024, 6, 15);
      var result = getWhereDates(before: before);
      expect(result.key, '$timestampColumn < ?');
      expect(result.value, [before.millisecondsSinceEpoch]);
    });

    test('returns after clause when after is provided', () {
      var after = DateTime(2024, 1, 1);
      var result = getWhereDates(after: after);
      expect(result.key, '$timestampColumn > ?');
      expect(result.value, [after.millisecondsSinceEpoch]);
    });

    test('returns combined clause when both dates provided', () {
      var before = DateTime(2024, 12, 31);
      var after = DateTime(2024, 1, 1);
      var result = getWhereDates(before: before, after: after);
      expect(result.key, '$timestampColumn < ? and $timestampColumn > ?');
      expect(result.value, [
        before.millisecondsSinceEpoch,
        after.millisecondsSinceEpoch,
      ]);
    });
  });

  group('Log', () {
    test('constructor sets message and level', () {
      var log = Log('test message', LogLevels.info);
      expect(log.message, 'test message');
      expect(log.level, LogLevels.info);
      expect(log.timestamp, isNotNull);
    });

    test('toMap creates valid map', () {
      var log = Log('error occurred', LogLevels.error);
      var map = log.toMap();
      expect(map[messageColumn], 'error occurred');
      expect(map[levelColumn], LogLevels.error.index);
      expect(map[timestampColumn], isA<int>());
    });

    test('fromMap restores log correctly', () {
      var now = DateTime.now();
      var map = <String, Object?>{
        idColumn: 1,
        levelColumn: LogLevels.warning.index,
        messageColumn: 'warning message',
        timestampColumn: now.millisecondsSinceEpoch,
      };
      var log = Log.fromMap(map);
      expect(log.id, 1);
      expect(log.level, LogLevels.warning);
      expect(log.message, 'warning message');
      expect(log.timestamp.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    });

    test('toString includes timestamp, level, and message', () {
      var log = Log('test', LogLevels.debug);
      var str = log.toString();
      expect(str, contains('debug'));
      expect(str, contains('test'));
    });

    test('toMap and fromMap roundtrip', () {
      var original = Log('roundtrip test', LogLevels.info);
      original.id = 42;
      var map = original.toMap();
      var restored = Log.fromMap(map);
      expect(restored.id, original.id);
      expect(restored.message, original.message);
      expect(restored.level, original.level);
    });
  });

  group('LogLevels', () {
    test('has correct number of values', () {
      expect(LogLevels.values.length, 4);
    });

    test('has correct ordering', () {
      expect(LogLevels.debug.index, 0);
      expect(LogLevels.info.index, 1);
      expect(LogLevels.warning.index, 2);
      expect(LogLevels.error.index, 3);
    });
  });

  group('constants', () {
    test('table and column names are correct', () {
      expect(logTable, 'logs');
      expect(idColumn, '_id');
      expect(levelColumn, 'level');
      expect(messageColumn, 'message');
      expect(timestampColumn, 'timestamp');
    });
  });
}
