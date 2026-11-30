import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';

/// Numbers arrive in E.164 — right for dialling, unreadable on a card.
void main() {
  test('a US number reads like a phone number', () {
    expect(Fmt.phone('+12285550107'), '(228) 555-0107');
    expect(Fmt.phone('2285550107'), '(228) 555-0107');
    expect(Fmt.phone('1 (228) 555-0107'), '(228) 555-0107');
  });

  test('anything not US-shaped is left as it came', () {
    expect(Fmt.phone('+525512345678'), '+525512345678');
    expect(Fmt.phone('+442071838750'), '+442071838750');
    expect(Fmt.phone('787473'), '787473');
    expect(Fmt.phone(''), '');
  });

  test('a name never gets mangled into a number', () {
    expect(Fmt.phone('Alicia Nguyen'), 'Alicia Nguyen');
  });
}
