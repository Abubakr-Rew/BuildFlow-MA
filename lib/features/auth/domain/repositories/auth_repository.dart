import 'package:buildflow/core/error/failures.dart';
import 'package:buildflow/core/error/result.dart';
import 'package:buildflow/features/auth/domain/entities/user.dart';

/// Auth repository contract. Implemented by FakeAuthRepository and
/// SupabaseAuthRepository.
abstract class AuthRepository {
  /// Authenticate with email and password.
  Future<Result<User>> login({
    required String email,
    required String password,
  });

  /// Emails a code for a new password to [email]. Succeeds for an unknown
  /// email too: the answer must not tell who has an account.
  Future<Result<void>> requestPasswordReset(String email);

  /// Sets [newPassword] with the [code] from that email and signs in. A
  /// wrong, used or expired code is `invalidResetCode`; a password the
  /// server refuses is `validation`, and the code is spent then.
  Future<Result<User>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  /// Register a member with an invite code. The role and company come from
  /// the code; an unknown, used or expired code is `invalidInviteCode`,
  /// a registered email is `emailTaken` (the code stays valid then).
  Future<Result<User>> joinWithInviteCode({
    required String email,
    required String password,
    required String name,
    required String inviteCode,
  });

  /// Restore session from stored token.
  Future<Result<User>> restoreSession();

  /// Clear the current session.
  ///
  /// The user is signed out on this device by the time the call returns
  /// control the first time (before its first `await`): `AuthNotifier`
  /// switches to the login screen then, without waiting for the server.
  /// Whatever the server's part does afterwards, however late, must not
  /// touch a session signed in meanwhile.
  Future<Result<void>> logout();

  /// Fires when the session ends without [logout]: it can no longer be
  /// refreshed, or the server says the account is gone. Carries why
  /// (`sessionExpired`, `accountDisabled`).
  Stream<Failure> get sessionEnded;

  /// Get the current authenticated user, or null.
  User? get currentUser;
}
