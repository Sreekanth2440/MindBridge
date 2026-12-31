import 'package:mindbridge/features/auth/models/auth_user.dart';

/// Exception thrown when mock authentication fails.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Mock authentication service used while the Django REST backend is pending.
///
/// Keeps an in-memory store of registered accounts during the app session and
/// includes a pre-seeded demo account so flows can be tested immediately.
class MockAuthService {
  MockAuthService._();

  static final MockAuthService instance = MockAuthService._();

  static const String demoEmail = 'demo@mindbridge.app';
  static const String demoPassword = 'MindBridge123';

  final Map<String, _StoredMockAccount> _accounts = {
    demoEmail: const _StoredMockAccount(
      user: AuthUser(
        id: 'demo-user-001',
        fullName: 'Alex Rivera',
        email: demoEmail,
      ),
      password: demoPassword,
    ),
  };

  /// Simulates logging in via `POST /api/auth/login/`.
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final String normalizedEmail = email.trim().toLowerCase();
    final _StoredMockAccount? account = _accounts[normalizedEmail];

    if (account == null || account.password != password) {
      throw const AuthException(
        'Invalid email or password. Try demo@mindbridge.app / MindBridge123.',
      );
    }

    return account.user;
  }

  /// Simulates creating an account via `POST /api/auth/register/`.
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final String normalizedEmail = email.trim().toLowerCase();
    if (_accounts.containsKey(normalizedEmail)) {
      throw const AuthException(
        'An account with this email already exists. Please log in instead.',
      );
    }

    final AuthUser newUser = AuthUser(
      id: 'user-${_accounts.length + 1}',
      fullName: fullName.trim(),
      email: normalizedEmail,
    );

    _accounts[normalizedEmail] = _StoredMockAccount(
      user: newUser,
      password: password,
    );

    return newUser;
  }
}

class _StoredMockAccount {
  const _StoredMockAccount({
    required this.user,
    required this.password,
  });

  final AuthUser user;
  final String password;
}
