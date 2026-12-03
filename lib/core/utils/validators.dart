/// Form validators returning null on success, error string on failure.
abstract final class Validators {
  static String? email(String? value, {required String requiredMsg, required String invalidMsg}) {
    if (value == null || value.trim().isEmpty) return requiredMsg;
    final regex = RegExp(r'^[\w\-.+]+@[\w\-]+\.[\w\-]{2,}$');
    if (!regex.hasMatch(value.trim())) return invalidMsg;
    return null;
  }

  static String? password(String? value, {required String requiredMsg, required String shortMsg, int minLength = 6}) {
    if (value == null || value.isEmpty) return requiredMsg;
    if (value.length < minLength) return shortMsg;
    return null;
  }

  /// The password reset code from the email: 6–8 digits (the local stack
  /// sends 6, the hosted project's default is 8); spaces are ignored.
  static String? resetCode(String? value, {required String requiredMsg, required String invalidMsg}) {
    final code = (value ?? '').replaceAll(RegExp(r'\s'), '');
    if (code.isEmpty) return requiredMsg;
    if (!RegExp(r'^\d{6,8}$').hasMatch(code)) return invalidMsg;
    return null;
  }

  static String? required(String? value, {required String message}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }
}
