import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/backend/backend_providers.dart';
import '../../../app/preferences_provider.dart';

/// Shown first when choosing a translation language: the app's own four.
const suggestedLanguageCodes = ['en', 'am', 'om', 'ti'];

/// The languages the catalog listed when this app was built, the
/// suggested ones first, then by English name: used until the catalog's
/// own list has been read (see [translationLanguagesProvider]).
const builtInLanguages = <TranslationLanguage>[
  TranslationLanguage(code: 'en', english: 'English', native: 'English'),
  TranslationLanguage(code: 'am', english: 'Amharic', native: 'አማርኛ'),
  TranslationLanguage(
    code: 'om',
    english: 'Afaan Oromo',
    native: 'Afaan Oromoo',
  ),
  TranslationLanguage(code: 'ti', english: 'Tigrinya', native: 'ትግርኛ'),
  TranslationLanguage(code: 'aa', english: 'Afar', native: 'Qafaraf'),
  TranslationLanguage(code: 'af', english: 'Afrikaans', native: 'Afrikaans'),
  TranslationLanguage(code: 'sq', english: 'Albanian', native: 'Shqip'),
  TranslationLanguage(code: 'ar', english: 'Arabic', native: 'العربية'),
  TranslationLanguage(code: 'hy', english: 'Armenian', native: 'Հայերեն'),
  TranslationLanguage(
    code: 'az',
    english: 'Azerbaijani',
    native: 'Azərbaycanca',
  ),
  TranslationLanguage(code: 'eu', english: 'Basque', native: 'Euskara'),
  TranslationLanguage(code: 'be', english: 'Belarusian', native: 'Беларуская'),
  TranslationLanguage(code: 'bn', english: 'Bengali', native: 'বাংলা'),
  TranslationLanguage(code: 'bs', english: 'Bosnian', native: 'Bosanski'),
  TranslationLanguage(code: 'bg', english: 'Bulgarian', native: 'Български'),
  TranslationLanguage(code: 'my', english: 'Burmese', native: 'မြန်မာ'),
  TranslationLanguage(code: 'ca', english: 'Catalan', native: 'Català'),
  TranslationLanguage(
    code: 'zh-Hans',
    english: 'Chinese (Simplified)',
    native: '简体中文',
  ),
  TranslationLanguage(
    code: 'zh-Hant',
    english: 'Chinese (Traditional)',
    native: '繁體中文',
  ),
  TranslationLanguage(code: 'hr', english: 'Croatian', native: 'Hrvatski'),
  TranslationLanguage(code: 'cs', english: 'Czech', native: 'Čeština'),
  TranslationLanguage(code: 'da', english: 'Danish', native: 'Dansk'),
  TranslationLanguage(code: 'nl', english: 'Dutch', native: 'Nederlands'),
  TranslationLanguage(code: 'et', english: 'Estonian', native: 'Eesti'),
  TranslationLanguage(code: 'fil', english: 'Filipino', native: 'Filipino'),
  TranslationLanguage(code: 'fi', english: 'Finnish', native: 'Suomi'),
  TranslationLanguage(code: 'fr', english: 'French', native: 'Français'),
  TranslationLanguage(code: 'gl', english: 'Galician', native: 'Galego'),
  TranslationLanguage(code: 'ka', english: 'Georgian', native: 'ქართული'),
  TranslationLanguage(code: 'de', english: 'German', native: 'Deutsch'),
  TranslationLanguage(code: 'gez', english: 'Geʽez', native: 'ግዕዝ'),
  TranslationLanguage(code: 'el', english: 'Greek', native: 'Ελληνικά'),
  TranslationLanguage(code: 'gu', english: 'Gujarati', native: 'ગુજરાતી'),
  TranslationLanguage(code: 'ha', english: 'Hausa', native: 'Hausa'),
  TranslationLanguage(code: 'he', english: 'Hebrew', native: 'עברית'),
  TranslationLanguage(code: 'hi', english: 'Hindi', native: 'हिन्दी'),
  TranslationLanguage(code: 'hu', english: 'Hungarian', native: 'Magyar'),
  TranslationLanguage(code: 'is', english: 'Icelandic', native: 'Íslenska'),
  TranslationLanguage(code: 'ig', english: 'Igbo', native: 'Igbo'),
  TranslationLanguage(
    code: 'id',
    english: 'Indonesian',
    native: 'Bahasa Indonesia',
  ),
  TranslationLanguage(code: 'ga', english: 'Irish', native: 'Gaeilge'),
  TranslationLanguage(code: 'it', english: 'Italian', native: 'Italiano'),
  TranslationLanguage(code: 'ja', english: 'Japanese', native: '日本語'),
  TranslationLanguage(code: 'kn', english: 'Kannada', native: 'ಕನ್ನಡ'),
  TranslationLanguage(code: 'kk', english: 'Kazakh', native: 'Қазақ'),
  TranslationLanguage(code: 'km', english: 'Khmer', native: 'ខ្មែរ'),
  TranslationLanguage(
    code: 'rw',
    english: 'Kinyarwanda',
    native: 'Kinyarwanda',
  ),
  TranslationLanguage(code: 'ko', english: 'Korean', native: '한국어'),
  TranslationLanguage(code: 'ku', english: 'Kurdish', native: 'Kurdî'),
  TranslationLanguage(code: 'ky', english: 'Kyrgyz', native: 'Кыргызча'),
  TranslationLanguage(code: 'lo', english: 'Lao', native: 'ລາວ'),
  TranslationLanguage(code: 'lv', english: 'Latvian', native: 'Latviešu'),
  TranslationLanguage(code: 'ln', english: 'Lingala', native: 'Lingála'),
  TranslationLanguage(code: 'lt', english: 'Lithuanian', native: 'Lietuvių'),
  TranslationLanguage(code: 'lg', english: 'Luganda', native: 'Luganda'),
  TranslationLanguage(code: 'mk', english: 'Macedonian', native: 'Македонски'),
  TranslationLanguage(code: 'mg', english: 'Malagasy', native: 'Malagasy'),
  TranslationLanguage(code: 'ms', english: 'Malay', native: 'Bahasa Melayu'),
  TranslationLanguage(code: 'ml', english: 'Malayalam', native: 'മലയാളം'),
  TranslationLanguage(code: 'mt', english: 'Maltese', native: 'Malti'),
  TranslationLanguage(code: 'mr', english: 'Marathi', native: 'मराठी'),
  TranslationLanguage(code: 'mn', english: 'Mongolian', native: 'Монгол'),
  TranslationLanguage(code: 'ne', english: 'Nepali', native: 'नेपाली'),
  TranslationLanguage(code: 'nb', english: 'Norwegian', native: 'Norsk bokmål'),
  TranslationLanguage(code: 'ny', english: 'Nyanja', native: 'Chinyanja'),
  TranslationLanguage(code: 'ps', english: 'Pashto', native: 'پښتو'),
  TranslationLanguage(code: 'fa', english: 'Persian', native: 'فارسی'),
  TranslationLanguage(code: 'pl', english: 'Polish', native: 'Polski'),
  TranslationLanguage(code: 'pt', english: 'Portuguese', native: 'Português'),
  TranslationLanguage(code: 'pa', english: 'Punjabi', native: 'ਪੰਜਾਬੀ'),
  TranslationLanguage(code: 'ro', english: 'Romanian', native: 'Română'),
  TranslationLanguage(code: 'ru', english: 'Russian', native: 'Русский'),
  TranslationLanguage(code: 'sr', english: 'Serbian', native: 'Српски'),
  TranslationLanguage(code: 'sn', english: 'Shona', native: 'chiShona'),
  TranslationLanguage(code: 'sid', english: 'Sidamo', native: 'Sidaamu Afoo'),
  TranslationLanguage(code: 'si', english: 'Sinhala', native: 'සිංහල'),
  TranslationLanguage(code: 'sk', english: 'Slovak', native: 'Slovenčina'),
  TranslationLanguage(code: 'sl', english: 'Slovenian', native: 'Slovenščina'),
  TranslationLanguage(code: 'so', english: 'Somali', native: 'Soomaali'),
  TranslationLanguage(code: 'es', english: 'Spanish', native: 'Español'),
  TranslationLanguage(code: 'sw', english: 'Swahili', native: 'Kiswahili'),
  TranslationLanguage(code: 'sv', english: 'Swedish', native: 'Svenska'),
  TranslationLanguage(code: 'tg', english: 'Tajik', native: 'Тоҷикӣ'),
  TranslationLanguage(code: 'ta', english: 'Tamil', native: 'தமிழ்'),
  TranslationLanguage(code: 'te', english: 'Telugu', native: 'తెలుగు'),
  TranslationLanguage(code: 'th', english: 'Thai', native: 'ไทย'),
  TranslationLanguage(code: 'tr', english: 'Turkish', native: 'Türkçe'),
  TranslationLanguage(code: 'tk', english: 'Turkmen', native: 'Türkmençe'),
  TranslationLanguage(code: 'uk', english: 'Ukrainian', native: 'Українська'),
  TranslationLanguage(code: 'ur', english: 'Urdu', native: 'اردو'),
  TranslationLanguage(code: 'uz', english: 'Uzbek', native: 'Oʻzbekcha'),
  TranslationLanguage(code: 'vi', english: 'Vietnamese', native: 'Tiếng Việt'),
  TranslationLanguage(code: 'cy', english: 'Welsh', native: 'Cymraeg'),
  TranslationLanguage(code: 'wal', english: 'Wolaytta', native: 'Wolayttatto'),
  TranslationLanguage(code: 'wo', english: 'Wolof', native: 'Wolof'),
  TranslationLanguage(code: 'xh', english: 'Xhosa', native: 'isiXhosa'),
  TranslationLanguage(code: 'yo', english: 'Yoruba', native: 'Yorùbá'),
  TranslationLanguage(code: 'zu', english: 'Zulu', native: 'isiZulu'),
];

final _log = Logger('lyrics.languages');

/// The languages songs can be translated into: the catalog's list, saved
/// on the phone, so a language a moderator adds shows without an app
/// update; the last saved list, or [builtInLanguages], until it loads or
/// when it can't.
final translationLanguagesProvider =
    NotifierProvider<TranslationLanguages, List<TranslationLanguage>>(
      TranslationLanguages.new,
    );

class TranslationLanguages extends Notifier<List<TranslationLanguage>> {
  static const savedKey = 'translationLanguages';

  @override
  List<TranslationLanguage> build() {
    unawaited(_refresh());
    final saved = ref.read(sharedPreferencesProvider).getString(savedKey);
    if (saved == null) return builtInLanguages;
    try {
      return [
        for (final l in jsonDecode(saved) as List<Object?>)
          TranslationLanguage.fromJson(l),
      ];
    } on Object catch (e) {
      _log.warning('Saved languages unreadable', e);
      return builtInLanguages;
    }
  }

  Future<void> _refresh() async {
    final catalog = ref.read(catalogRepositoryProvider);
    if (catalog == null) return;
    try {
      final languages = await catalog.languages();
      if (languages.isEmpty || !ref.mounted) return;
      state = languages;
      await ref
          .read(sharedPreferencesProvider)
          .setString(
            savedKey,
            jsonEncode([for (final l in languages) l.toJson()]),
          );
    } on ZemaFailure catch (e) {
      _log.info('Languages not refreshed: ${e.message}');
    }
  }
}

/// The language [code] in [languages], or null.
TranslationLanguage? languageIn(
  List<TranslationLanguage> languages,
  String code,
) => languages.where((l) => l.code == code).firstOrNull;

/// How [code] is shown: the language's own name, or the code.
String languageLabel(String code, [List<TranslationLanguage>? languages]) =>
    languageIn(languages ?? builtInLanguages, code)?.native ?? code;

/// The [languages] whose English or own name, or code, contain [query],
/// ignoring case; all of them for an empty query.
List<TranslationLanguage> searchLanguages(
  List<TranslationLanguage> languages,
  String query,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return languages;
  return [
    for (final l in languages)
      if (l.english.toLowerCase().contains(q) ||
          l.native.toLowerCase().contains(q) ||
          l.code.toLowerCase() == q)
        l,
  ];
}
