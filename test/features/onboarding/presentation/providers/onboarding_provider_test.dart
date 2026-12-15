import 'package:buildflow/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> restored(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(onboardingDoneProvider.notifier).restore();
    return container;
  }

  test('a fresh install has not seen the onboarding', () async {
    final container = await restored({});
    expect(container.read(onboardingDoneProvider), isFalse);
  });

  test('restores the saved flag', () async {
    final container = await restored({OnboardingNotifier.storageKey: true});
    expect(container.read(onboardingDoneProvider), isTrue);
  });

  test('complete() sets the flag at once and saves it', () async {
    final container = await restored({});
    final saving =
        container.read(onboardingDoneProvider.notifier).complete();
    expect(container.read(onboardingDoneProvider), isTrue);
    await saving;

    final next = ProviderContainer();
    addTearDown(next.dispose);
    await next.read(onboardingDoneProvider.notifier).restore();
    expect(next.read(onboardingDoneProvider), isTrue);
  });
}
