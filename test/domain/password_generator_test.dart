import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:passvera/domain/password_generator.dart';

void main() {
  test('generates requested length with all enabled groups represented', () {
    final password = VaultPasswordGenerator.generate(
      options: const PasswordGeneratorOptions(length: 16),
      random: Random(42),
    );

    expect(password, hasLength(16));
    expect(password, matches(RegExp(r'[A-Z]')));
    expect(password, matches(RegExp(r'[a-z]')));
    expect(password, matches(RegExp(r'[0-9]')));
    expect(
      password.split('').any(VaultPasswordGenerator.symbolChars.contains),
      isTrue,
    );
  });

  test('respects disabled character groups (e.g. no symbols)', () {
    final password = VaultPasswordGenerator.generate(
      options: const PasswordGeneratorOptions(
        length: 24,
        symbols: false,
      ),
      random: Random(7),
    );

    expect(password, hasLength(24));
    expect(password, matches(RegExp(r'^[A-Za-z0-9]+$')));
  });

  test('clamps length to allowed range', () {
    final tooShort = VaultPasswordGenerator.generate(
      options: const PasswordGeneratorOptions(length: 2),
      random: Random(1),
    );
    final tooLong = VaultPasswordGenerator.generate(
      options: const PasswordGeneratorOptions(length: 200),
      random: Random(1),
    );

    expect(tooShort, hasLength(PasswordGeneratorOptions.minLength));
    expect(tooLong, hasLength(PasswordGeneratorOptions.maxLength));
  });

  test('falls back to lowercase if all groups are disabled', () {
    final password = VaultPasswordGenerator.generate(
      options: const PasswordGeneratorOptions(
        length: 12,
        uppercase: false,
        lowercase: false,
        digits: false,
        symbols: false,
      ),
      random: Random(3),
    );

    expect(password, hasLength(12));
    expect(password, matches(RegExp(r'^[a-z]+$')));
  });
}
