import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:obtainium/custom_errors.dart';

void main() {
  group('ObtainiumError', () {
    test('stores message', () {
      var error = ObtainiumError('test error');
      expect(error.message, 'test error');
    });

    test('toString returns message', () {
      var error = ObtainiumError('test error message');
      expect(error.toString(), 'test error message');
    });

    test('unexpected defaults to false', () {
      var error = ObtainiumError('test');
      expect(error.unexpected, false);
    });

    test('unexpected can be set to true', () {
      var error = ObtainiumError('test', unexpected: true);
      expect(error.unexpected, true);
    });
  });

  group('MultiAppMultiError', () {
    test('add stores error for app', () {
      var multi = MultiAppMultiError();
      multi.add('com.example.app1', 'Error 1');
      expect(multi.rawErrors['com.example.app1'], 'Error 1');
    });

    test('add groups same errors together', () {
      var multi = MultiAppMultiError();
      multi.add('app1', 'Same error');
      multi.add('app2', 'Same error');
      expect(multi.idsByErrorString['Same error']?.length, 2);
      expect(multi.idsByErrorString['Same error'], contains('app1'));
      expect(multi.idsByErrorString['Same error'], contains('app2'));
    });

    test('add handles different errors separately', () {
      var multi = MultiAppMultiError();
      multi.add('app1', 'Error A');
      multi.add('app2', 'Error B');
      expect(multi.idsByErrorString.length, 2);
    });

    test('add stores app names', () {
      var multi = MultiAppMultiError();
      multi.add('com.example.app', 'Error', appName: 'My App');
      expect(multi.appIdNames['com.example.app'], 'My App');
    });

    test('add converts SocketException to message string', () {
      var multi = MultiAppMultiError();
      var socketError = const SocketException('Connection refused');
      multi.add('app1', socketError);
      expect(multi.rawErrors['app1'], 'Connection refused');
    });

    test('errorString formats with app name when available', () {
      var multi = MultiAppMultiError();
      multi.add('com.example', 'Network error', appName: 'Example App');
      var result = multi.errorString('com.example');
      expect(result, 'Example App: Network error');
    });

    test('errorString shows id when no app name', () {
      var multi = MultiAppMultiError();
      multi.add('com.example', 'Network error');
      var result = multi.errorString('com.example');
      expect(result, 'com.example: Network error');
    });

    test('errorString includes id with name when requested', () {
      var multi = MultiAppMultiError();
      multi.add('com.example', 'Error', appName: 'App');
      var result = multi.errorString('com.example', includeIdsWithNames: true);
      expect(result, 'App (com.example): Error');
    });

    test('toString combines all error entries', () {
      var multi = MultiAppMultiError();
      multi.add('app1', 'Error A');
      multi.add('app2', 'Error B');
      var str = multi.toString();
      expect(str, contains('Error A'));
      expect(str, contains('Error B'));
      expect(str, contains('app1'));
      expect(str, contains('app2'));
    });

    test('unexpected is true by default', () {
      var multi = MultiAppMultiError();
      expect(multi.unexpected, true);
    });
  });

  group('list2FriendlyString', () {
    test('returns single item as-is', () {
      expect(list2FriendlyString(['one']), 'one');
    });

    test('handles empty list', () {
      expect(list2FriendlyString([]), '');
    });

    test('joins two items with "and" connector', () {
      var result = list2FriendlyString(['first', 'second']);
      expect(result, contains('first'));
      expect(result, contains('second'));
      expect(result, contains('and'));
    });

    test('joins three or more items with commas and "and"', () {
      var result = list2FriendlyString(['a', 'b', 'c']);
      expect(result, 'a, b and c');
    });

    test('joins four items correctly', () {
      var result = list2FriendlyString(['a', 'b', 'c', 'd']);
      expect(result, 'a, b, c and d');
    });

    test('joins five items correctly', () {
      var result = list2FriendlyString(['a', 'b', 'c', 'd', 'e']);
      expect(result, 'a, b, c, d and e');
    });
  });
}
