/// A language lyrics can be translated into: its code (see
/// `SongTranslation.language`), its name in English, and its own name.
typedef TranslationLanguage = ({String code, String english, String native});

/// Shown first when choosing a translation language: the app's own four.
const suggestedLanguageCodes = ['en', 'am', 'om', 'ti'];

/// Every language offered, by English name after the suggested ones.
const translationLanguages = <TranslationLanguage>[
  (code: 'en', english: 'English', native: 'English'),
  (code: 'am', english: 'Amharic', native: 'አማርኛ'),
  (code: 'om', english: 'Afaan Oromo', native: 'Afaan Oromoo'),
  (code: 'ti', english: 'Tigrinya', native: 'ትግርኛ'),
  (code: 'aa', english: 'Afar', native: 'Qafaraf'),
  (code: 'af', english: 'Afrikaans', native: 'Afrikaans'),
  (code: 'sq', english: 'Albanian', native: 'Shqip'),
  (code: 'ar', english: 'Arabic', native: 'العربية'),
  (code: 'hy', english: 'Armenian', native: 'Հայերեն'),
  (code: 'az', english: 'Azerbaijani', native: 'Azərbaycanca'),
  (code: 'eu', english: 'Basque', native: 'Euskara'),
  (code: 'be', english: 'Belarusian', native: 'Беларуская'),
  (code: 'bn', english: 'Bengali', native: 'বাংলা'),
  (code: 'bs', english: 'Bosnian', native: 'Bosanski'),
  (code: 'bg', english: 'Bulgarian', native: 'Български'),
  (code: 'my', english: 'Burmese', native: 'မြန်မာ'),
  (code: 'ca', english: 'Catalan', native: 'Català'),
  (code: 'zh-Hans', english: 'Chinese (Simplified)', native: '简体中文'),
  (code: 'zh-Hant', english: 'Chinese (Traditional)', native: '繁體中文'),
  (code: 'hr', english: 'Croatian', native: 'Hrvatski'),
  (code: 'cs', english: 'Czech', native: 'Čeština'),
  (code: 'da', english: 'Danish', native: 'Dansk'),
  (code: 'nl', english: 'Dutch', native: 'Nederlands'),
  (code: 'et', english: 'Estonian', native: 'Eesti'),
  (code: 'fil', english: 'Filipino', native: 'Filipino'),
  (code: 'fi', english: 'Finnish', native: 'Suomi'),
  (code: 'fr', english: 'French', native: 'Français'),
  (code: 'gl', english: 'Galician', native: 'Galego'),
  (code: 'ka', english: 'Georgian', native: 'ქართული'),
  (code: 'de', english: 'German', native: 'Deutsch'),
  (code: 'gez', english: 'Geʽez', native: 'ግዕዝ'),
  (code: 'el', english: 'Greek', native: 'Ελληνικά'),
  (code: 'gu', english: 'Gujarati', native: 'ગુજરાતી'),
  (code: 'ha', english: 'Hausa', native: 'Hausa'),
  (code: 'he', english: 'Hebrew', native: 'עברית'),
  (code: 'hi', english: 'Hindi', native: 'हिन्दी'),
  (code: 'hu', english: 'Hungarian', native: 'Magyar'),
  (code: 'is', english: 'Icelandic', native: 'Íslenska'),
  (code: 'ig', english: 'Igbo', native: 'Igbo'),
  (code: 'id', english: 'Indonesian', native: 'Bahasa Indonesia'),
  (code: 'ga', english: 'Irish', native: 'Gaeilge'),
  (code: 'it', english: 'Italian', native: 'Italiano'),
  (code: 'ja', english: 'Japanese', native: '日本語'),
  (code: 'kn', english: 'Kannada', native: 'ಕನ್ನಡ'),
  (code: 'kk', english: 'Kazakh', native: 'Қазақ'),
  (code: 'km', english: 'Khmer', native: 'ខ្មែរ'),
  (code: 'rw', english: 'Kinyarwanda', native: 'Kinyarwanda'),
  (code: 'ko', english: 'Korean', native: '한국어'),
  (code: 'ku', english: 'Kurdish', native: 'Kurdî'),
  (code: 'ky', english: 'Kyrgyz', native: 'Кыргызча'),
  (code: 'lo', english: 'Lao', native: 'ລາວ'),
  (code: 'lv', english: 'Latvian', native: 'Latviešu'),
  (code: 'ln', english: 'Lingala', native: 'Lingála'),
  (code: 'lt', english: 'Lithuanian', native: 'Lietuvių'),
  (code: 'lg', english: 'Luganda', native: 'Luganda'),
  (code: 'mk', english: 'Macedonian', native: 'Македонски'),
  (code: 'mg', english: 'Malagasy', native: 'Malagasy'),
  (code: 'ms', english: 'Malay', native: 'Bahasa Melayu'),
  (code: 'ml', english: 'Malayalam', native: 'മലയാളം'),
  (code: 'mt', english: 'Maltese', native: 'Malti'),
  (code: 'mr', english: 'Marathi', native: 'मराठी'),
  (code: 'mn', english: 'Mongolian', native: 'Монгол'),
  (code: 'ne', english: 'Nepali', native: 'नेपाली'),
  (code: 'nb', english: 'Norwegian', native: 'Norsk bokmål'),
  (code: 'ny', english: 'Nyanja', native: 'Chinyanja'),
  (code: 'ps', english: 'Pashto', native: 'پښتو'),
  (code: 'fa', english: 'Persian', native: 'فارسی'),
  (code: 'pl', english: 'Polish', native: 'Polski'),
  (code: 'pt', english: 'Portuguese', native: 'Português'),
  (code: 'pa', english: 'Punjabi', native: 'ਪੰਜਾਬੀ'),
  (code: 'ro', english: 'Romanian', native: 'Română'),
  (code: 'ru', english: 'Russian', native: 'Русский'),
  (code: 'sr', english: 'Serbian', native: 'Српски'),
  (code: 'sn', english: 'Shona', native: 'chiShona'),
  (code: 'sid', english: 'Sidamo', native: 'Sidaamu Afoo'),
  (code: 'si', english: 'Sinhala', native: 'සිංහල'),
  (code: 'sk', english: 'Slovak', native: 'Slovenčina'),
  (code: 'sl', english: 'Slovenian', native: 'Slovenščina'),
  (code: 'so', english: 'Somali', native: 'Soomaali'),
  (code: 'es', english: 'Spanish', native: 'Español'),
  (code: 'sw', english: 'Swahili', native: 'Kiswahili'),
  (code: 'sv', english: 'Swedish', native: 'Svenska'),
  (code: 'tg', english: 'Tajik', native: 'Тоҷикӣ'),
  (code: 'ta', english: 'Tamil', native: 'தமிழ்'),
  (code: 'te', english: 'Telugu', native: 'తెలుగు'),
  (code: 'th', english: 'Thai', native: 'ไทย'),
  (code: 'tr', english: 'Turkish', native: 'Türkçe'),
  (code: 'tk', english: 'Turkmen', native: 'Türkmençe'),
  (code: 'uk', english: 'Ukrainian', native: 'Українська'),
  (code: 'ur', english: 'Urdu', native: 'اردو'),
  (code: 'uz', english: 'Uzbek', native: 'Oʻzbekcha'),
  (code: 'vi', english: 'Vietnamese', native: 'Tiếng Việt'),
  (code: 'cy', english: 'Welsh', native: 'Cymraeg'),
  (code: 'wal', english: 'Wolaytta', native: 'Wolayttatto'),
  (code: 'wo', english: 'Wolof', native: 'Wolof'),
  (code: 'xh', english: 'Xhosa', native: 'isiXhosa'),
  (code: 'yo', english: 'Yoruba', native: 'Yorùbá'),
  (code: 'zu', english: 'Zulu', native: 'isiZulu'),
];

/// The language [code] names, or null for one not offered.
TranslationLanguage? translationLanguage(String code) =>
    translationLanguages.where((l) => l.code == code).firstOrNull;

/// How [code] is shown: the language's own name, or the code.
String languageLabel(String code) => translationLanguage(code)?.native ?? code;

/// The languages whose English or own name, or code, contain [query],
/// ignoring case; all of them for an empty query.
List<TranslationLanguage> searchLanguages(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return translationLanguages;
  return [
    for (final l in translationLanguages)
      if (l.english.toLowerCase().contains(q) ||
          l.native.toLowerCase().contains(q) ||
          l.code.toLowerCase() == q)
        l,
  ];
}
