import 'package:passvera/domain/authenticator_entry.dart';

/// Result of reading authenticator entries from storage.
///
/// Valid entries remain usable even if one stored entry is damaged, while
/// [corruptedCount] lets callers warn the user or refuse to overwrite backups.
class AuthenticatorLoadResult {
  const AuthenticatorLoadResult({
    required this.entries,
    this.corruptedCount = 0,
  });

  final List<AuthenticatorEntry> entries;
  final int corruptedCount;

  bool get hasCorrupted => corruptedCount > 0;
}
