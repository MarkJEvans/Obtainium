import 'package:flutter_test/flutter_test.dart';
import 'package:obtainium/custom_errors.dart';
import 'package:obtainium/providers/source_provider.dart';

void main() {
  group('preStandardizeUrl', () {
    test('adds https scheme when no scheme is present', () {
      expect(preStandardizeUrl('github.com/user/repo'), 'https://github.com/user/repo');
    });

    test('preserves https scheme', () {
      expect(preStandardizeUrl('https://github.com/user/repo'), 'https://github.com/user/repo');
    });

    test('preserves http scheme', () {
      expect(preStandardizeUrl('http://github.com/user/repo'), 'http://github.com/user/repo');
    });

    test('removes trailing slash from path', () {
      expect(preStandardizeUrl('https://github.com/user/repo/'), 'https://github.com/user/repo/');
    });

    test('removes duplicate slashes in path', () {
      expect(preStandardizeUrl('https://github.com//user//repo'), 'https://github.com/user/repo');
    });

    test('throws UnsupportedURLError for URL without a dot', () {
      expect(() => preStandardizeUrl('localhost'), throwsA(isA<UnsupportedURLError>()));
    });

    test('throws UnsupportedURLError for dot at end', () {
      expect(() => preStandardizeUrl('something.'), throwsA(isA<UnsupportedURLError>()));
    });

    test('handles URL with query parameters', () {
      var result = preStandardizeUrl('https://example.com/path?key=value');
      expect(result, contains('example.com'));
      expect(result, contains('key=value'));
    });
  });

  group('getSourceRegex', () {
    test('creates regex from single host', () {
      expect(getSourceRegex(['github.com']), '(github\\.com)');
    });

    test('creates regex from multiple hosts', () {
      expect(getSourceRegex(['github.com', 'gitlab.com']), '(github\\.com|gitlab\\.com)');
    });

    test('escapes dots in host names', () {
      var result = getSourceRegex(['example.co.uk']);
      expect(result, '(example\\.co\\.uk)');
    });

    test('handles empty list', () {
      expect(getSourceRegex([]), '()');
    });
  });

  group('stringMapListTo2DList', () {
    test('converts list of MapEntry to 2D list', () {
      var input = [
        const MapEntry('name1', 'url1'),
        const MapEntry('name2', 'url2'),
      ];
      var result = stringMapListTo2DList(input);
      expect(result, [
        ['name1', 'url1'],
        ['name2', 'url2'],
      ]);
    });

    test('handles empty list', () {
      expect(stringMapListTo2DList([]), []);
    });

    test('handles single entry', () {
      var input = [const MapEntry('key', 'value')];
      expect(stringMapListTo2DList(input), [['key', 'value']]);
    });
  });

  group('assumed2DlistToStringMapList', () {
    test('converts 2D list to list of MapEntry', () {
      var input = [
        ['name1', 'url1'],
        ['name2', 'url2'],
      ];
      var result = assumed2DlistToStringMapList(input);
      expect(result.length, 2);
      expect(result[0].key, 'name1');
      expect(result[0].value, 'url1');
      expect(result[1].key, 'name2');
      expect(result[1].value, 'url2');
    });

    test('handles empty list', () {
      expect(assumed2DlistToStringMapList([]), []);
    });

    test('roundtrips with stringMapListTo2DList', () {
      var original = [
        const MapEntry('a', 'b'),
        const MapEntry('c', 'd'),
      ];
      var roundtripped = assumed2DlistToStringMapList(stringMapListTo2DList(original));
      expect(roundtripped.length, original.length);
      expect(roundtripped[0].key, original[0].key);
      expect(roundtripped[0].value, original[0].value);
      expect(roundtripped[1].key, original[1].key);
      expect(roundtripped[1].value, original[1].value);
    });
  });

  group('getApkUrlsFromUrls', () {
    test('extracts APK filename from URL', () {
      var result = getApkUrlsFromUrls(['https://example.com/releases/app-v1.0.apk']);
      expect(result.length, 1);
      expect(result[0].key, 'app-v1.0.apk');
      expect(result[0].value, 'https://example.com/releases/app-v1.0.apk');
    });

    test('uses last path segment when no .apk found', () {
      var result = getApkUrlsFromUrls(['https://example.com/releases/download/v1.0']);
      expect(result.length, 1);
      expect(result[0].key, 'v1.0');
      expect(result[0].value, 'https://example.com/releases/download/v1.0');
    });

    test('handles multiple URLs', () {
      var result = getApkUrlsFromUrls([
        'https://example.com/app-arm64.apk',
        'https://example.com/app-x86.apk',
      ]);
      expect(result.length, 2);
      expect(result[0].key, 'app-arm64.apk');
      expect(result[1].key, 'app-x86.apk');
    });

    test('handles empty list', () {
      expect(getApkUrlsFromUrls([]), []);
    });

    test('handles URL with .apk in non-last segment', () {
      var result = getApkUrlsFromUrls(['https://example.com/app.apk/download']);
      expect(result.length, 1);
      expect(result[0].key, 'app.apk');
    });
  });

  group('filterApks', () {
    final testApks = [
      const MapEntry('app-arm64-v8a.apk', 'https://example.com/arm64.apk'),
      const MapEntry('app-armeabi-v7a.apk', 'https://example.com/arm.apk'),
      const MapEntry('app-x86_64.apk', 'https://example.com/x86_64.apk'),
      const MapEntry('app-universal.apk', 'https://example.com/universal.apk'),
    ];

    test('filters APKs by regex', () {
      var result = filterApks(testApks, 'arm64', false);
      expect(result.length, 1);
      expect(result[0].key, 'app-arm64-v8a.apk');
    });

    test('inverts filter when invert is true', () {
      var result = filterApks(testApks, 'arm64', true);
      expect(result.length, 3);
      expect(result.every((e) => !e.key.contains('arm64')), true);
    });

    test('returns all when filter is null', () {
      var result = filterApks(testApks, null, false);
      expect(result.length, 4);
    });

    test('returns all when filter is empty', () {
      var result = filterApks(testApks, '', false);
      expect(result.length, 4);
    });

    test('returns empty when no match', () {
      var result = filterApks(testApks, 'mips', false);
      expect(result.length, 0);
    });

    test('supports regex patterns', () {
      var result = filterApks(testApks, 'arm(64|eabi)', false);
      expect(result.length, 2);
    });
  });

  group('replaceMatchGroupsInString', () {
    test('replaces single match group reference', () {
      var match = RegExp(r'v(\d+)\.(\d+)\.(\d+)').firstMatch('v1.2.3')!;
      var result = replaceMatchGroupsInString(match, r'$1.$2.$3');
      expect(result, '1.2.3');
    });

    test('handles numeric-only string as group reference', () {
      var match = RegExp(r'v(\d+)\.(\d+)').firstMatch('v1.2')!;
      var result = replaceMatchGroupsInString(match, '1');
      expect(result, '1');
    });

    test('returns null when no group references found', () {
      var match = RegExp(r'v(\d+)').firstMatch('v1')!;
      var result = replaceMatchGroupsInString(match, 'nogroups');
      expect(result, null);
    });

    test('replaces group 0 (full match)', () {
      var match = RegExp(r'v\d+\.\d+').firstMatch('version: v1.2 release')!;
      var result = replaceMatchGroupsInString(match, r'$0');
      expect(result, 'v1.2');
    });

    test('handles escaped dollar signs', () {
      var match = RegExp(r'v(\d+)').firstMatch('v5')!;
      var result = replaceMatchGroupsInString(match, r'\$1');
      expect(result, r'$1');
    });
  });

  group('extractVersion', () {
    test('returns null when regex is null', () {
      var result = extractVersion(null, null, 'v1.2.3');
      expect(result, null);
    });

    test('returns null when regex is empty', () {
      var result = extractVersion('', null, 'v1.2.3');
      expect(result, null);
    });

    test('extracts version with simple regex', () {
      var result = extractVersion(r'(\d+\.\d+\.\d+)', r'$1', 'Release v1.2.3 stable');
      expect(result, '1.2.3');
    });

    test('uses last match when multiple matches exist', () {
      var result = extractVersion(r'(\d+\.\d+)', r'$1', 'v1.0 -> v2.0');
      expect(result, '2.0');
    });

    test('defaults to group 0 when matchGroupString is empty', () {
      var result = extractVersion(r'\d+\.\d+\.\d+', '', 'version 3.4.5');
      expect(result, '3.4.5');
    });

    test('throws NoVersionError when regex does not match', () {
      expect(
        () => extractVersion(r'\d+\.\d+\.\d+', null, 'no version here'),
        throwsA(isA<NoVersionError>()),
      );
    });
  });

  group('regExValidator', () {
    test('returns null for valid regex', () {
      expect(regExValidator(r'^\d+$'), null);
    });

    test('returns null for null input', () {
      expect(regExValidator(null), null);
    });

    test('returns null for empty input', () {
      expect(regExValidator(''), null);
    });

    test('returns non-null for invalid regex', () {
      expect(regExValidator('[invalid'), isNotNull);
    });

    test('returns non-null for unclosed group', () {
      expect(regExValidator('(unclosed'), isNotNull);
    });
  });

  group('intValidator', () {
    test('returns null for valid integer string', () {
      expect(intValidator('42'), null);
    });

    test('returns null for negative integer', () {
      expect(intValidator('-5'), null);
    });

    test('returns null for zero', () {
      expect(intValidator('0'), null);
    });

    test('returns non-null for non-integer', () {
      expect(intValidator('abc'), isNotNull);
    });

    test('returns non-null for null input', () {
      expect(intValidator(null), isNotNull);
    });

    test('returns non-null for float', () {
      expect(intValidator('3.14'), isNotNull);
    });

    test('returns non-null for zero when positive required', () {
      expect(intValidator('0', positive: true), isNotNull);
    });

    test('returns non-null for negative when positive required', () {
      expect(intValidator('-1', positive: true), isNotNull);
    });

    test('returns null for positive integer when positive required', () {
      expect(intValidator('5', positive: true), null);
    });
  });

  group('isTempId', () {
    test('returns true for numeric-only ID', () {
      var app = App(
        '12345', 'https://example.com', 'author', 'name',
        null, '1.0', [], 0, {}, null, false,
      );
      expect(isTempId(app), true);
    });

    test('returns false for non-numeric ID', () {
      var app = App(
        'com.example.app', 'https://example.com', 'author', 'name',
        null, '1.0', [], 0, {}, null, false,
      );
      expect(isTempId(app), false);
    });

    test('returns false for mixed alphanumeric ID', () {
      var app = App(
        'app123name', 'https://example.com', 'author', 'name',
        null, '1.0', [], 0, {}, null, false,
      );
      expect(isTempId(app), false);
    });
  });

  group('isVersionPseudo', () {
    test('returns true when trackOnly is true', () {
      var app = App(
        'id', 'url', 'author', 'name',
        '1.0', '2.0', [], 0, {'trackOnly': true, 'versionDetection': true}, null, false,
      );
      expect(isVersionPseudo(app), true);
    });

    test('returns true when versionDetection is false and installed', () {
      var app = App(
        'id', 'url', 'author', 'name',
        '1.0', '2.0', [], 0, {'trackOnly': false, 'versionDetection': false}, null, false,
      );
      expect(isVersionPseudo(app), true);
    });

    test('returns false when versionDetection is true and not trackOnly', () {
      var app = App(
        'id', 'url', 'author', 'name',
        '1.0', '2.0', [], 0, {'trackOnly': false, 'versionDetection': true}, null, false,
      );
      expect(isVersionPseudo(app), false);
    });

    test('returns false when not installed and versionDetection is false', () {
      var app = App(
        'id', 'url', 'author', 'name',
        null, '2.0', [], 0, {'trackOnly': false, 'versionDetection': false}, null, false,
      );
      expect(isVersionPseudo(app), false);
    });
  });

  group('App', () {
    test('toJson and fromJson roundtrip preserves data', () {
      var app = App(
        'com.example.app',
        'https://github.com/user/repo',
        'TestAuthor',
        'TestApp',
        '1.0.0',
        '2.0.0',
        [const MapEntry('app.apk', 'https://example.com/app.apk')],
        0,
        {'trackOnly': false, 'versionDetection': true},
        DateTime(2024, 1, 1),
        false,
        categories: ['tools'],
      );
      var json = app.toJson();
      var restored = App.fromJson(json);
      expect(restored.id, app.id);
      expect(restored.url, app.url);
      expect(restored.author, app.author);
      expect(restored.name, app.name);
      expect(restored.installedVersion, app.installedVersion);
      expect(restored.latestVersion, app.latestVersion);
      expect(restored.preferredApkIndex, app.preferredApkIndex);
      expect(restored.pinned, app.pinned);
      expect(restored.categories, app.categories);
    });

    test('finalName returns overrideName when set', () {
      var app = App(
        'id', 'url', 'author', 'Original Name',
        null, '1.0', [], 0, {'appName': 'Override Name'}, null, false,
      );
      expect(app.finalName, 'Override Name');
    });

    test('finalName returns name when no override', () {
      var app = App(
        'id', 'url', 'author', 'Original Name',
        null, '1.0', [], 0, {'appName': ''}, null, false,
      );
      expect(app.finalName, 'Original Name');
    });

    test('finalAuthor returns overrideAuthor when set', () {
      var app = App(
        'id', 'url', 'Original Author', 'name',
        null, '1.0', [], 0, {'appAuthor': 'Override Author'}, null, false,
      );
      expect(app.finalAuthor, 'Override Author');
    });

    test('finalAuthor returns author when no override', () {
      var app = App(
        'id', 'url', 'Original Author', 'name',
        null, '1.0', [], 0, {'appAuthor': ''}, null, false,
      );
      expect(app.finalAuthor, 'Original Author');
    });

    test('deepCopy creates independent copy', () {
      var app = App(
        'id', 'url', 'author', 'name',
        '1.0', '2.0', [], 0, {'key': 'value'}, null, false,
      );
      var copy = app.deepCopy();
      copy.additionalSettings['key'] = 'modified';
      expect(app.additionalSettings['key'], 'value');
    });
  });

  group('AppNames', () {
    test('stores author and name', () {
      var names = AppNames('TestAuthor', 'TestApp');
      expect(names.author, 'TestAuthor');
      expect(names.name, 'TestApp');
    });
  });

  group('APKDetails', () {
    test('stores version, urls, and names', () {
      var details = APKDetails(
        '1.0.0',
        [const MapEntry('app.apk', 'https://example.com/app.apk')],
        AppNames('Author', 'App'),
        releaseDate: DateTime(2024, 6, 1),
        changeLog: 'Fixed bugs',
      );
      expect(details.version, '1.0.0');
      expect(details.apkUrls.length, 1);
      expect(details.names.author, 'Author');
      expect(details.releaseDate, DateTime(2024, 6, 1));
      expect(details.changeLog, 'Fixed bugs');
    });
  });
}
