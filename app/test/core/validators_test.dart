import 'package:flutter_test/flutter_test.dart';
import 'package:noor_al_iman/core/utils/validators.dart';

void main() {
  test('email', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('a@b'), isNotNull);
    expect(Validators.email('teacher1@nooraliman.jo'), isNull);
  });

  test('phone is optional but must be Jordanian', () {
    expect(Validators.phone(''), isNull);
    expect(Validators.phone('0791234567'), isNull);
    expect(Validators.phone('0761234567'), isNotNull);
  });

  test('name length', () {
    expect(Validators.name('A'), isNotNull);
    expect(Validators.name('Ali'), isNull);
  });

  test('int in range', () {
    expect(Validators.intInRange('0', 1, 50), isNotNull);
    expect(Validators.intInRange('x', 1, 50), isNotNull);
    expect(Validators.intInRange('25', 1, 50), isNull);
  });
}
