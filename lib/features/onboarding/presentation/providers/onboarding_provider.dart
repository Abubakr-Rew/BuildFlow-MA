import 'package:buildflow/core/storage/storage_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether this install has already seen the onboarding. Read once in
/// main() before the first frame, so the router's redirect can use it
/// synchronously; logout doesn't reset it.
final onboardingDoneProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);

class OnboardingNotifier extends Notifier<bool> {
  static const storageKey = 'onboarding_done';

  // Startup waits for the restore, so never let storage hold it up for long.
  static const _restoreTimeout = Duration(seconds: 1);

  @override
  bool build() => false;

  /// Loads the saved flag. If storage fails the onboarding shows again,
  /// which is harmless.
  Future<void> restore() async {
    try {
      final saved = await ref
          .read(localStorageProvider)
          .readBool(storageKey)
          .timeout(_restoreTimeout);
      state = saved ?? false;
    } catch (e) {
      debugPrint('Onboarding flag restore failed: $e');
    }
  }

  /// Marks the onboarding as seen: the router leaves it for the login
  /// screen at once, and the flag is saved for the next launches.
  Future<void> complete() async {
    state = true;
    try {
      await ref.read(localStorageProvider).saveBool(storageKey, value: true);
    } catch (e) {
      debugPrint('Onboarding flag save failed: $e');
    }
  }
}
