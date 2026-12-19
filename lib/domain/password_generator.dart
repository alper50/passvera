import 'dart:math';

/// Options for [VaultPasswordGenerator].
class PasswordGeneratorOptions {
  const PasswordGeneratorOptions({
    this.length = 32,
    this.uppercase = true,
    this.lowercase = true,
    this.digits = true,
    this.symbols = true,
  });

  static const int minLength = 8;
  static const int maxLength = 64;
  static const List<int> presets = [12, 16, 24, 32];

  final int length;
  final bool uppercase;
  final bool lowercase;
  final bool digits;
  final bool symbols;

  int get enabledGroupCount =>
      (uppercase ? 1 : 0) +
      (lowercase ? 1 : 0) +
      (digits ? 1 : 0) +
      (symbols ? 1 : 0);

  bool get hasAnyGroup => enabledGroupCount > 0;

  PasswordGeneratorOptions copyWith({
    int? length,
    bool? uppercase,
    bool? lowercase,
    bool? digits,
    bool? symbols,
  }) {
    return PasswordGeneratorOptions(
      length: length ?? this.length,
      uppercase: uppercase ?? this.uppercase,
      lowercase: lowercase ?? this.lowercase,
      digits: digits ?? this.digits,
      symbols: symbols ?? this.symbols,
    );
  }
}

/// Cryptographically secure password generator using [Random.secure].
///
/// Guarantees at least one character from every enabled character group and
/// shuffles the result with Fisher-Yates so required characters have no fixed
/// positions.
class VaultPasswordGenerator {
  VaultPasswordGenerator._();

  static const String uppercaseChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String lowercaseChars = 'abcdefghijklmnopqrstuvwxyz';
  static const String digitChars = '0123456789';
  static const String symbolChars = r'!@#$%^&*()-_=+[]{};:,.?';

  static String generate({
    PasswordGeneratorOptions options = const PasswordGeneratorOptions(),
    Random? random,
  }) {
    final rng = random ?? Random.secure();
    final pools = <String>[
      if (options.uppercase) uppercaseChars,
      if (options.lowercase) lowercaseChars,
      if (options.digits) digitChars,
      if (options.symbols) symbolChars,
    ];
    if (pools.isEmpty) {
      pools.add(lowercaseChars);
    }

    final length = options.length.clamp(
      PasswordGeneratorOptions.minLength,
      PasswordGeneratorOptions.maxLength,
    );
    final combined = pools.join();
    final chars = <String>[
      // Ensure every enabled group appears at least once.
      for (final pool in pools) pool[rng.nextInt(pool.length)],
      for (var i = pools.length; i < length; i++)
        combined[rng.nextInt(combined.length)],
    ];

    // Fisher-Yates shuffle.
    for (var i = chars.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = chars[i];
      chars[i] = chars[j];
      chars[j] = tmp;
    }
    return chars.join();
  }
}
