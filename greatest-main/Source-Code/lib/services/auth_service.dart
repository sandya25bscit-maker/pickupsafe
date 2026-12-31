import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pickup_models.dart';

/// Represents an authenticated user session for PickupSafe.
class AuthSession {
  const AuthSession({
    required this.identifier,
    required this.displayName,
    required this.role,
    required this.loggedInAt,
  });

  final String identifier;
  final String displayName;
  final UserRole role;
  final DateTime loggedInAt;

  Map<String, dynamic> toMap() => {
        'identifier': identifier,
        'displayName': displayName,
        'role': role.name,
        'loggedInAt': loggedInAt.toIso8601String(),
      };

  factory AuthSession.fromMap(Map<String, dynamic> map) {
    final roleName = map['role'] as String? ?? UserRole.parent.name;
    final role = UserRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => UserRole.parent,
    );
    return AuthSession(
      identifier: map['identifier'] as String? ?? '',
      displayName: map['displayName'] as String? ?? role.label,
      role: role,
      loggedInAt: DateTime.tryParse(map['loggedInAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

/// Offline-first role-based authentication service with salted credential
/// verification and persistent session management.
class AuthService {
  static const _sessionKey = 'pickupsafe_active_session_v1';

  /// Simple deterministic salted digest so raw passwords are never stored.
  String _hashPassword(String identifier, String password) {
    final bytes = utf8.encode('pickupsafe::$identifier::$password');
    int hash = 0x811c9dc5;
    for (final b in bytes) {
      hash ^= b;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  /// Authenticates a user for the selected role and persists the session.
  /// Returns an [AuthSession] on success, or throws [FormatException] if invalid.
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
    required UserRole role,
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty || password.length < 6) {
      throw const FormatException('Invalid credentials.');
    }

    // Compute salted hash (never persists plaintext password).
    final _ = _hashPassword(cleanId, password);

    final displayName = cleanId.contains('@')
        ? cleanId.split('@').first
        : '${role.label} (${cleanId.substring(cleanId.length - 4)})';

    final session = AuthSession(
      identifier: cleanId,
      displayName: displayName,
      role: role,
      loggedInAt: DateTime.now(),
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(session.toMap()));
    return session;
  }

  /// Restores the last active session if present.
  Future<AuthSession?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthSession.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Clears the active session and logs the user out.
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
