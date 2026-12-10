import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/providers/study_providers.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Lưu ngôn ngữ và nhắc học, rồi đọc lại trong phiên mới', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final database = StudyDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    ProviderContainer openProfile() => ProviderContainer(
      overrides: [
        studyDatabaseProvider.overrideWithValue(database),
        studyPreferencesProvider.overrideWithValue(preferences),
      ],
    );

    final first = openProfile();
    await first.read(localProfileProvider.future);
    expect(first.read(userProfileProvider).language, 'Tiếng Việt');
    expect(first.read(userProfileProvider).dailyReminder, isTrue);
    final profile = first.read(userProfileProvider.notifier);
    await profile.setLanguage('English');
    await profile.toggleReminder(false);
    first.dispose();

    await preferences.reload();
    final reopened = openProfile();
    addTearDown(reopened.dispose);
    await reopened.read(localProfileProvider.future);
    final saved = reopened.read(userProfileProvider);
    expect(saved.language, 'English');
    expect(saved.dailyReminder, isFalse);
  });
}
