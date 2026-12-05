import '../failures.dart';
import 'lyrics_models.dart';

/// A song's lyrics in another language: each written line's translation,
/// found by the line's text, so a correction that keeps a line keeps its
/// translation, and a line written twice is translated once.
class SongTranslation {
  const SongTranslation({required this.language, this.lines = const {}});

  /// Reads `{"language", "lines": [{"text", "translation"}]}` (see
  /// [toJson]). Throws [LyricsFormatFailure] when it is malformed.
  factory SongTranslation.fromJson(Object? json) {
    if (json is! Map) {
      throw const LyricsFormatFailure('A translation must be a JSON object');
    }
    final language = json['language'];
    final lines = json['lines'];
    if (language is! String || lines is! List) {
      throw const LyricsFormatFailure(
        'A translation needs "language" and "lines"',
      );
    }
    final translated = <String, String>{};
    for (final line in lines) {
      if (line case {
        'text': final String text,
        'translation': final String translation,
      }) {
        translated[text] = translation;
      } else {
        throw const LyricsFormatFailure(
          'A translated line needs "text" and "translation"',
        );
      }
    }
    return SongTranslation(language: language, lines: translated);
  }

  /// The language's code, as BCP 47 writes it: `en`, `am`, `pt-BR`.
  final String language;

  /// Each original line's text, trimmed, to its translation.
  final Map<String, String> lines;

  /// The translation of the line written [text], or null.
  String? of(String text) => lines[text.trim()];

  /// This translation with [text]'s line translated as [translation], or
  /// untranslated when it is blank.
  SongTranslation withLine(String text, String translation) {
    final original = text.trim();
    final translated = translation.trim();
    return SongTranslation(
      language: language,
      lines: {
        for (final MapEntry(:key, :value) in lines.entries)
          if (key != original) key: value,
        if (translated.isNotEmpty) original: translated,
      },
    );
  }

  /// Only the lines [song] still writes, in the song's order.
  SongTranslation forSong(Song song) => SongTranslation(
    language: language,
    lines: {for (final text in writtenLineTexts(song)) text: ?lines[text]},
  );

  Map<String, Object?> toJson() => {
    'language': language,
    'lines': [
      for (final MapEntry(:key, :value) in lines.entries)
        {'text': key, 'translation': value},
    ],
  };

  @override
  bool operator ==(Object other) =>
      other is SongTranslation &&
      other.language == language &&
      other.lines.length == lines.length &&
      lines.entries.every((e) => other.lines[e.key] == e.value);

  @override
  int get hashCode => Object.hash(
    language,
    Object.hashAllUnordered([
      for (final e in lines.entries) Object.hash(e.key, e.value),
    ]),
  );

  @override
  String toString() => 'SongTranslation($language, ${lines.length} lines)';
}

/// [song]'s written lines' texts, trimmed, each once, in written order:
/// the lines a translation translates.
List<String> writtenLineTexts(Song song) => {
  for (final section in song.sections)
    for (final line in section.lines)
      if (line.text.trim().isNotEmpty) line.text.trim(),
}.toList();

final _language = RegExp(r'^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$');

/// Whether [code] can be a translation's language (see
/// [SongTranslation.language]).
bool isValidLanguageCode(String code) =>
    code.length <= 35 && _language.hasMatch(code);

/// A language songs can be translated into, as the catalog lists it.
class TranslationLanguage {
  const TranslationLanguage({
    required this.code,
    required this.english,
    required this.native,
  });

  /// Reads `{"code", "english", "native"}`. Throws [LyricsFormatFailure]
  /// when it is malformed.
  factory TranslationLanguage.fromJson(Object? json) => switch (json) {
    {
      'code': final String code,
      'english': final String english,
      'native': final String native,
    } =>
      TranslationLanguage(code: code, english: english, native: native),
    _ => throw const LyricsFormatFailure(
      'A language needs "code", "english" and "native"',
    ),
  };

  /// See [SongTranslation.language].
  final String code;

  /// Its name in English.
  final String english;

  /// Its name in itself.
  final String native;

  Map<String, Object?> toJson() => {
    'code': code,
    'english': english,
    'native': native,
  };

  @override
  bool operator ==(Object other) =>
      other is TranslationLanguage &&
      other.code == code &&
      other.english == english &&
      other.native == native;

  @override
  int get hashCode => Object.hash(code, english, native);

  @override
  String toString() => 'TranslationLanguage($code)';
}
