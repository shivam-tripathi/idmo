import 'package:flutter_test/flutter_test.dart';
import 'package:app/features/settings/data/validation/input_validator.dart';

void main() {
  group('InputValidator - Email Validation', () {
    test('should return true for valid email addresses', () {
      // Valid email formats
      expect(InputValidator.isValidEmail('test@example.com'), true);
      expect(InputValidator.isValidEmail('user.name@domain.co.uk'), true);
      expect(InputValidator.isValidEmail('first-last@test-domain.com'), true);
      expect(InputValidator.isValidEmail('user_123@example.org'), true);
      expect(InputValidator.isValidEmail('a@b.co'), true);
    });

    test('should return false for invalid email addresses', () {
      // Invalid email formats
      expect(InputValidator.isValidEmail(''), false);
      expect(InputValidator.isValidEmail('notanemail'), false);
      expect(InputValidator.isValidEmail('@example.com'), false);
      expect(InputValidator.isValidEmail('user@'), false);
      expect(InputValidator.isValidEmail('user@.com'), false);
      expect(InputValidator.isValidEmail('user @example.com'), false);
      expect(InputValidator.isValidEmail('user@example'), false);
      expect(InputValidator.isValidEmail('user..name@example.com'), false);
    });

    test('should be case insensitive', () {
      expect(InputValidator.isValidEmail('Test@Example.COM'), true);
      expect(InputValidator.isValidEmail('USER@DOMAIN.ORG'), true);
    });
  });

  group('InputValidator - Password Validation', () {
    test('should return true for valid passwords', () {
      // Valid passwords with all requirements
      expect(InputValidator.isValidPassword('Password1'), true);
      expect(InputValidator.isValidPassword('MyP@ssw0rd'), true);
      expect(InputValidator.isValidPassword('Abcdefg1'), true);
      expect(InputValidator.isValidPassword('Test1234Pass'), true);
      expect(InputValidator.isValidPassword('aB3defgh'), true);
    });

    test('should return false for passwords shorter than 8 characters', () {
      expect(InputValidator.isValidPassword('Pass1'), false);
      expect(InputValidator.isValidPassword('Abc123'), false);
      expect(InputValidator.isValidPassword('aB1'), false);
    });

    test('should return false for passwords without uppercase letter', () {
      expect(InputValidator.isValidPassword('password1'), false);
      expect(InputValidator.isValidPassword('mypass123'), false);
      expect(InputValidator.isValidPassword('test1234'), false);
    });

    test('should return false for passwords without lowercase letter', () {
      expect(InputValidator.isValidPassword('PASSWORD1'), false);
      expect(InputValidator.isValidPassword('MYPASS123'), false);
      expect(InputValidator.isValidPassword('TEST1234'), false);
    });

    test('should return false for passwords without number', () {
      expect(InputValidator.isValidPassword('Password'), false);
      expect(InputValidator.isValidPassword('MyPassword'), false);
      expect(InputValidator.isValidPassword('TestPass'), false);
    });

    test('should return false for empty password', () {
      expect(InputValidator.isValidPassword(''), false);
    });
  });

  group('InputValidator - Age Validation', () {
    test('should return true for ages between 6 and 10 inclusive', () {
      expect(InputValidator.isValidAge(6), true);
      expect(InputValidator.isValidAge(7), true);
      expect(InputValidator.isValidAge(8), true);
      expect(InputValidator.isValidAge(9), true);
      expect(InputValidator.isValidAge(10), true);
    });

    test('should return false for ages below 6', () {
      expect(InputValidator.isValidAge(5), false);
      expect(InputValidator.isValidAge(0), false);
      expect(InputValidator.isValidAge(-1), false);
    });

    test('should return false for ages above 10', () {
      expect(InputValidator.isValidAge(11), false);
      expect(InputValidator.isValidAge(15), false);
      expect(InputValidator.isValidAge(100), false);
    });
  });

  group('InputValidator - Name Validation', () {
    test('should return true for valid names', () {
      expect(InputValidator.isValidName('John'), true);
      expect(InputValidator.isValidName('Mary Jane'), true);
      expect(InputValidator.isValidName('A'), true);
      expect(InputValidator.isValidName('X' * 50), true); // Exactly 50 chars
      expect(
          InputValidator.isValidName('  Trimmed  '), true); // Will be trimmed
    });

    test('should return false for empty or whitespace-only names', () {
      expect(InputValidator.isValidName(''), false);
      expect(InputValidator.isValidName('   '), false);
      expect(InputValidator.isValidName('\t\n'), false);
    });

    test('should return false for names longer than 50 characters', () {
      expect(InputValidator.isValidName('X' * 51), false);
      expect(InputValidator.isValidName('X' * 100), false);
    });

    test('should trim whitespace before validating length', () {
      // 50 chars + spaces should be valid after trimming
      expect(InputValidator.isValidName('  ${'X' * 50}  '), true);
      // 51 chars + spaces should be invalid even after trimming
      expect(InputValidator.isValidName('  ${'X' * 51}  '), false);
    });
  });

  group('InputValidator - Text Sanitization', () {
    test('should return trimmed text for valid input', () {
      expect(InputValidator.sanitizeText('hello'), 'hello');
      expect(InputValidator.sanitizeText('  hello  '), 'hello');
      expect(InputValidator.sanitizeText('\thello\n'), 'hello');
      expect(InputValidator.sanitizeText('  multiple  words  '),
          'multiple  words');
    });

    test('should return null for empty or whitespace-only input', () {
      expect(InputValidator.sanitizeText(''), null);
      expect(InputValidator.sanitizeText('   '), null);
      expect(InputValidator.sanitizeText('\t\n\r'), null);
    });

    test('should preserve internal whitespace', () {
      expect(InputValidator.sanitizeText('hello world'), 'hello world');
      expect(InputValidator.sanitizeText('  hello  world  '), 'hello  world');
    });
  });

  group('InputValidator - Interests Count Validation', () {
    test('should return true for counts between 1 and 10 inclusive', () {
      expect(InputValidator.isValidInterestsCount(1), true);
      expect(InputValidator.isValidInterestsCount(5), true);
      expect(InputValidator.isValidInterestsCount(10), true);
    });

    test('should return false for count of 0', () {
      expect(InputValidator.isValidInterestsCount(0), false);
    });

    test('should return false for counts above 10', () {
      expect(InputValidator.isValidInterestsCount(11), false);
      expect(InputValidator.isValidInterestsCount(20), false);
      expect(InputValidator.isValidInterestsCount(100), false);
    });

    test('should return false for negative counts', () {
      expect(InputValidator.isValidInterestsCount(-1), false);
      expect(InputValidator.isValidInterestsCount(-10), false);
    });
  });

  group('InputValidator - Interests List Validation', () {
    test('should return true for lists with 1 to 10 items', () {
      expect(InputValidator.isValidInterestsList(['reading']), true);
      expect(
        InputValidator.isValidInterestsList(['reading', 'math', 'science']),
        true,
      );
      expect(
        InputValidator.isValidInterestsList([
          'a',
          'b',
          'c',
          'd',
          'e',
          'f',
          'g',
          'h',
          'i',
          'j',
        ]),
        true,
      );
    });

    test('should return false for empty list', () {
      expect(InputValidator.isValidInterestsList([]), false);
    });

    test('should return false for lists with more than 10 items', () {
      expect(
        InputValidator.isValidInterestsList([
          'a',
          'b',
          'c',
          'd',
          'e',
          'f',
          'g',
          'h',
          'i',
          'j',
          'k',
        ]),
        false,
      );
    });
  });

  group('InputValidator - API Sanitization', () {
    test('should trim whitespace', () {
      expect(InputValidator.sanitizeForApi('  hello  '), 'hello');
      expect(InputValidator.sanitizeForApi('\thello\n'), 'hello');
    });

    test('should remove null bytes', () {
      expect(InputValidator.sanitizeForApi('hello\u0000world'), 'helloworld');
      expect(InputValidator.sanitizeForApi('\u0000test'), 'test');
    });

    test('should remove control characters except newlines and tabs', () {
      // Control characters should be removed
      expect(InputValidator.sanitizeForApi('hello\x01world'), 'helloworld');
      expect(InputValidator.sanitizeForApi('test\x1Fdata'), 'testdata');

      // Newlines and tabs should be preserved
      expect(InputValidator.sanitizeForApi('hello\nworld'), 'hello\nworld');
      expect(InputValidator.sanitizeForApi('hello\tworld'), 'hello\tworld');
    });

    test('should limit length to maxLength parameter', () {
      final longString = 'a' * 2000;
      expect(InputValidator.sanitizeForApi(longString).length, 1000);
      expect(
        InputValidator.sanitizeForApi(longString, maxLength: 500).length,
        500,
      );
    });

    test('should handle empty string', () {
      expect(InputValidator.sanitizeForApi(''), '');
    });

    test('should handle complex input with multiple issues', () {
      final input = '  \u0000hello\x01\nworld\x1F  ';
      final result = InputValidator.sanitizeForApi(input);
      expect(result, 'hello\nworld');
    });
  });

  group('InputValidator - Error Messages', () {
    test('should return appropriate error messages', () {
      expect(
        InputValidator.getEmailErrorMessage(),
        'Please enter a valid email address',
      );
      expect(
        InputValidator.getPasswordErrorMessage(),
        'Password must be at least 8 characters with 1 uppercase, 1 lowercase, and 1 number',
      );
      expect(
        InputValidator.getAgeErrorMessage(),
        'Child age must be between 6 and 10 years',
      );
      expect(
        InputValidator.getNameErrorMessage(),
        'Name must be between 1 and 50 characters',
      );
      expect(
        InputValidator.getEmptyTextErrorMessage(),
        'This field cannot be empty',
      );
      expect(
        InputValidator.getInterestsErrorMessage(),
        'Please select between 1 and 10 interests',
      );
    });
  });
}
