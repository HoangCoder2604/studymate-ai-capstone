import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'study_english.dart';

const studySupportedLocales = [Locale('vi'), Locale('en')];
const studyLocalizationDelegates = <LocalizationsDelegate<dynamic>>[
  _StudyMessagesDelegate(),
  ...GlobalMaterialLocalizations.delegates,
];

Locale studyLocale(String? language) =>
    Locale(language == 'English' ? 'en' : 'vi');

final _argumentPattern = RegExp(r'\{(\d+)\}');

class _StudyMessages {
  const _StudyMessages(this.useEnglish);

  final bool useEnglish;
}

class _StudyMessagesDelegate extends LocalizationsDelegate<_StudyMessages> {
  const _StudyMessagesDelegate();

  @override
  bool isSupported(Locale locale) => studySupportedLocales.contains(locale);

  @override
  Future<_StudyMessages> load(Locale locale) =>
      SynchronousFuture(_StudyMessages(locale.languageCode == 'en'));

  @override
  bool shouldReload(_StudyMessagesDelegate old) => false;
}

extension StudyLocalizations on BuildContext {
  String tr(String message, [List<Object?> arguments = const []]) {
    final useEnglish =
        Localizations.of<_StudyMessages>(this, _StudyMessages)?.useEnglish ??
        false;
    final template = useEnglish ? studyEnglish[message] ?? message : message;
    if (arguments.isEmpty) return template;
    return template.replaceAllMapped(_argumentPattern, (match) {
      final index = int.parse(match[1]!);
      return index < arguments.length ? '${arguments[index]}' : match[0]!;
    });
  }
}
