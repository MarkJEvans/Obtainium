import 'package:flutter_test/flutter_test.dart';
import 'package:obtainium/components/generated_form.dart';

void main() {
  group('GeneratedFormTextField', () {
    test('stores key and label', () {
      var field = GeneratedFormTextField('myKey', label: 'My Label');
      expect(field.key, 'myKey');
      expect(field.label, 'My Label');
    });

    test('has correct default values', () {
      var field = GeneratedFormTextField('key');
      expect(field.required, true);
      expect(field.max, 1);
      expect(field.password, false);
      expect(field.defaultValue, '');
    });

    test('ensureType converts value to string', () {
      var field = GeneratedFormTextField('key');
      expect(field.ensureType(42), '42');
      expect(field.ensureType(true), 'true');
      expect(field.ensureType('hello'), 'hello');
    });

    test('clone creates independent copy', () {
      var original = GeneratedFormTextField(
        'key',
        label: 'Label',
        required: false,
        max: 5,
        password: true,
        defaultValue: 'default',
      );
      var cloned = original.clone();
      expect(cloned.key, original.key);
      expect(cloned.label, original.label);
      expect(cloned.required, original.required);
      expect(cloned.max, original.max);
      expect(cloned.password, original.password);
      expect(cloned.defaultValue, original.defaultValue);
    });
  });

  group('GeneratedFormDropdown', () {
    test('stores key and options', () {
      var dropdown = GeneratedFormDropdown('key', [
        const MapEntry('opt1', 'Option 1'),
        const MapEntry('opt2', 'Option 2'),
      ]);
      expect(dropdown.key, 'key');
      expect(dropdown.opts?.length, 2);
    });

    test('ensureType converts value to string', () {
      var dropdown = GeneratedFormDropdown('key', []);
      expect(dropdown.ensureType(123), '123');
      expect(dropdown.ensureType(false), 'false');
    });

    test('clone creates independent copy', () {
      var original = GeneratedFormDropdown('key', [
        const MapEntry('a', 'A'),
      ], defaultValue: 'a');
      var cloned = original.clone();
      expect(cloned.key, original.key);
      expect(cloned.opts?.length, original.opts?.length);
      expect(cloned.defaultValue, original.defaultValue);
    });

    test('handles null options', () {
      var dropdown = GeneratedFormDropdown('key', null);
      expect(dropdown.opts, null);
    });

    test('supports disabled option keys', () {
      var dropdown = GeneratedFormDropdown('key', [
        const MapEntry('opt1', 'Option 1'),
        const MapEntry('opt2', 'Option 2'),
      ], disabledOptKeys: ['opt2']);
      expect(dropdown.disabledOptKeys, ['opt2']);
    });
  });

  group('GeneratedFormSwitch', () {
    test('stores key and label', () {
      var toggle = GeneratedFormSwitch('mySwitch', label: 'Toggle');
      expect(toggle.key, 'mySwitch');
      expect(toggle.label, 'Toggle');
    });

    test('defaults to false', () {
      var toggle = GeneratedFormSwitch('key');
      expect(toggle.defaultValue, false);
    });

    test('can be created with true default', () {
      var toggle = GeneratedFormSwitch('key', defaultValue: true);
      expect(toggle.defaultValue, true);
    });

    test('ensureType handles various truthy values', () {
      var toggle = GeneratedFormSwitch('key');
      expect(toggle.ensureType(true), true);
      expect(toggle.ensureType('true'), true);
      expect(toggle.ensureType(false), false);
      expect(toggle.ensureType('false'), false);
      expect(toggle.ensureType(null), false);
      expect(toggle.ensureType(0), false);
    });

    test('clone creates independent copy', () {
      var original = GeneratedFormSwitch('key', label: 'Test', defaultValue: true);
      var cloned = original.clone();
      expect(cloned.key, original.key);
      expect(cloned.label, original.label);
      expect(cloned.defaultValue, original.defaultValue);
      expect(cloned.disabled, false);
    });

    test('disabled defaults to false', () {
      var toggle = GeneratedFormSwitch('key');
      expect(toggle.disabled, false);
    });
  });

  group('GeneratedFormTagInput', () {
    test('stores key and label', () {
      var tag = GeneratedFormTagInput('tags', label: 'Tags');
      expect(tag.key, 'tags');
      expect(tag.label, 'Tags');
    });

    test('has correct defaults', () {
      var tag = GeneratedFormTagInput('key');
      expect(tag.singleSelect, false);
      expect(tag.showLabelWhenNotEmpty, true);
      expect(tag.emptyMessage, 'Input');
    });

    test('ensureType returns empty map for invalid input', () {
      var tag = GeneratedFormTagInput('key');
      expect(tag.ensureType('invalid'), {});
      expect(tag.ensureType(42), {});
    });

    test('ensureType returns valid map input unchanged', () {
      var tag = GeneratedFormTagInput('key');
      var input = <String, MapEntry<int, bool>>{'tag1': const MapEntry(0, true)};
      expect(tag.ensureType(input), input);
    });

    test('clone creates independent copy', () {
      var original = GeneratedFormTagInput(
        'key',
        label: 'Tags',
        singleSelect: true,
        emptyMessage: 'No tags',
      );
      var cloned = original.clone();
      expect(cloned.key, original.key);
      expect(cloned.singleSelect, original.singleSelect);
      expect(cloned.emptyMessage, original.emptyMessage);
    });
  });
}
