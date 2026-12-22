import 'package:flutter_test/flutter_test.dart';
import 'package:advanced_finance_manager/core/utils/validators.dart';

void main() {
  group('AppValidators.requiredField', () {
    test('returns error for null or blank string', () {
      expect(AppValidators.requiredField(null, fieldName: 'Description'), 'Description is required');
      expect(AppValidators.requiredField('   ', fieldName: 'Description'), 'Description is required');
    });

    test('returns null for non-empty text', () {
      expect(AppValidators.requiredField('Groceries'), isNull);
    });
  });

  group('AppValidators.positiveAmount', () {
    test('rejects empty, invalid, zero, and negative amounts', () {
      expect(AppValidators.positiveAmount(''), 'Amount is required');
      expect(AppValidators.positiveAmount('abc'), 'Enter a valid number');
      expect(AppValidators.positiveAmount('0'), 'Amount must be greater than 0');
      expect(AppValidators.positiveAmount('-250'), 'Amount must be greater than 0');
    });

    test('accepts valid positive amounts including commas', () {
      expect(AppValidators.positiveAmount('5000'), isNull);
      expect(AppValidators.positiveAmount('12,500.50'), isNull);
    });
  });
}