import 'package:flutter_test/flutter_test.dart';
import 'package:obtainium/app_sources/html.dart';

void main() {
  group('ensureAbsoluteUrl', () {
    test('returns absolute URL unchanged', () {
      var result = ensureAbsoluteUrl(
        'https://example.com/path',
        Uri.parse('https://other.com/base'),
      );
      expect(result, 'https://example.com/path');
    });

    test('resolves relative path against reference URL', () {
      var result = ensureAbsoluteUrl(
        '/downloads/app.apk',
        Uri.parse('https://example.com/releases/page'),
      );
      expect(result, 'https://example.com/downloads/app.apk');
    });

    test('resolves relative path without leading slash', () {
      var result = ensureAbsoluteUrl(
        'app.apk',
        Uri.parse('https://example.com/releases/'),
      );
      expect(result, 'https://example.com/releases/app.apk');
    });

    test('handles protocol-relative URLs', () {
      var result = ensureAbsoluteUrl(
        '//cdn.example.com/file.apk',
        Uri.parse('https://example.com/page'),
      );
      expect(result, 'https://cdn.example.com/file.apk');
    });

    test('handles http URLs', () {
      var result = ensureAbsoluteUrl(
        'http://example.com/file.apk',
        Uri.parse('https://other.com/page'),
      );
      expect(result, 'http://example.com/file.apk');
    });

    test('handles relative path with parent traversal', () {
      var result = ensureAbsoluteUrl(
        '../other/file.apk',
        Uri.parse('https://example.com/a/b/page'),
      );
      expect(result, 'https://example.com/a/other/file.apk');
    });
  });

  group('compareAlphaNumeric', () {
    test('compares pure numeric strings numerically', () {
      expect(compareAlphaNumeric('2', '10'), lessThan(0));
    });

    test('compares pure alphabetic strings lexicographically', () {
      expect(compareAlphaNumeric('abc', 'abd'), lessThan(0));
    });

    test('compares mixed strings correctly', () {
      expect(compareAlphaNumeric('file2', 'file10'), lessThan(0));
    });

    test('handles equal strings', () {
      expect(compareAlphaNumeric('abc123', 'abc123'), 0);
    });

    test('alphabetic parts come before numeric parts', () {
      expect(compareAlphaNumeric('abc', '123'), lessThan(0));
    });

    test('handles version-like strings', () {
      expect(compareAlphaNumeric('v1', 'v2'), lessThan(0));
      expect(compareAlphaNumeric('v10', 'v2'), greaterThan(0));
    });

    test('shorter string is less when prefix matches', () {
      expect(compareAlphaNumeric('abc', 'abc1'), lessThan(0));
    });

    test('handles single character strings', () {
      expect(compareAlphaNumeric('a', 'b'), lessThan(0));
      expect(compareAlphaNumeric('1', '2'), lessThan(0));
    });
  });

  group('collectAllStringsFromJSONObject', () {
    test('extracts string from simple string value', () {
      expect(collectAllStringsFromJSONObject('hello'), ['hello']);
    });

    test('extracts strings from flat list', () {
      var result = collectAllStringsFromJSONObject(['a', 'b', 'c']);
      expect(result, ['a', 'b', 'c']);
    });

    test('extracts strings from flat map', () {
      var result = collectAllStringsFromJSONObject({'key1': 'val1', 'key2': 'val2'});
      expect(result, containsAll(['val1', 'val2']));
    });

    test('extracts strings from nested structure', () {
      var result = collectAllStringsFromJSONObject({
        'level1': {
          'level2': ['nested_string'],
        },
        'flat': 'top_level',
      });
      expect(result, containsAll(['nested_string', 'top_level']));
    });

    test('handles empty list', () {
      expect(collectAllStringsFromJSONObject([]), []);
    });

    test('handles empty map', () {
      expect(collectAllStringsFromJSONObject(<String, dynamic>{}), []);
    });

    test('skips non-string values in list', () {
      var result = collectAllStringsFromJSONObject(['hello', 42, true, 'world']);
      expect(result, ['hello', 'world']);
    });

    test('handles deeply nested structures', () {
      var result = collectAllStringsFromJSONObject({
        'a': {
          'b': {
            'c': ['deep'],
          },
        },
      });
      expect(result, ['deep']);
    });
  });

  group('getLinksInLines', () {
    test('extracts HTTP links from text', () {
      var result = getLinksInLines('Download from https://example.com/app.apk here');
      expect(result.length, 1);
      expect(result[0].key, 'https://example.com/app.apk');
    });

    test('extracts multiple links', () {
      var result = getLinksInLines(
        'Link 1: https://a.com/file1.apk Link 2: https://b.com/file2.apk',
      );
      expect(result.length, 2);
    });

    test('extracts http links', () {
      var result = getLinksInLines('Visit http://example.com/page');
      expect(result.length, 1);
      expect(result[0].key, 'http://example.com/page');
    });

    test('extracts ftp links', () {
      var result = getLinksInLines('File at ftp://files.example.com/app.apk');
      expect(result.length, 1);
      expect(result[0].key, 'ftp://files.example.com/app.apk');
    });

    test('returns empty list for text without links', () {
      expect(getLinksInLines('no links here'), []);
    });

    test('extracts last path segment as value', () {
      var result = getLinksInLines('https://example.com/path/filename.apk');
      expect(result[0].value, 'filename.apk');
    });

    test('handles links with query parameters', () {
      var result = getLinksInLines('https://example.com/download?file=app.apk');
      expect(result.length, 1);
      expect(result[0].key, contains('example.com'));
    });
  });
}
