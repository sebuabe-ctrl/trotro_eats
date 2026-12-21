import 'package:flutter_test/flutter_test.dart';
import 'package:trotro_eats/features/sms/data/sms_api.dart';

void main() {
  group('toInternational', () {
    test('converts a local number', () {
      expect(toInternational('0241234567'), '233241234567');
    });

    test('removes spaces and the plus sign', () {
      expect(toInternational('+233 24 123 4567'), '233241234567');
    });

    test('leaves an international number alone', () {
      expect(toInternational('233501112222'), '233501112222');
    });
  });
}
