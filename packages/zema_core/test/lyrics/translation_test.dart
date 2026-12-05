import 'package:test/test.dart';
import 'package:zema_core/zema_core.dart';

const _song = Song(
  id: 'selam',
  title: 'Selam',
  sections: [
    LyricSection(
      id: 'v',
      kind: SectionKind.verse,
      lines: [LyricLine('ሰላም ለዚህ ቤት'), LyricLine(' ሰላም ለእናንተ ')],
    ),
    LyricSection(
      id: 'c',
      kind: SectionKind.chorus,
      lines: [LyricLine('ሰላም ለዚህ ቤት')],
    ),
  ],
  playOrder: ['v', 'c'],
);

void main() {
  group('SongTranslation', () {
    test('finds a line by its text, trimmed; a repeated line once', () {
      final t = const SongTranslation(language: 'en')
          .withLine('ሰላም ለእናንተ', ' Peace to you ');
      expect(t.of(' ሰላም ለእናንተ '), 'Peace to you');
      expect(t.of('ሰላም ለዚህ ቤት'), isNull);
      expect(writtenLineTexts(_song), ['ሰላም ለዚህ ቤት', 'ሰላም ለእናንተ']);
    });

    test('a blank translation removes the line', () {
      final t = const SongTranslation(language: 'en')
          .withLine('ሰላም ለዚህ ቤት', 'Peace')
          .withLine('ሰላም ለዚህ ቤት', '  ');
      expect(t.lines, isEmpty);
    });

    test('forSong keeps the song\'s lines, in its order', () {
      const t = SongTranslation(
        language: 'en',
        lines: {'ሰላም ለእናንተ': 'Peace to you', 'gone': 'Gone', 'ሰላም ለዚህ ቤት': 'P'},
      );
      expect(t.forSong(_song).lines.keys, ['ሰላም ለዚህ ቤት', 'ሰላም ለእናንተ']);
    });

    test('JSON round trip, and malformed JSON fails', () {
      const t = SongTranslation(language: 'pt-BR', lines: {'a': 'b'});
      expect(SongTranslation.fromJson(t.toJson()), t);
      expect(
        () => SongTranslation.fromJson({
          'language': 'en',
          'lines': [
            {'text': 'a'},
          ],
        }),
        throwsA(isA<LyricsFormatFailure>()),
      );
    });

    test('language codes', () {
      for (final ok in ['en', 'am', 'gez', 'pt-BR', 'zh-Hant']) {
        expect(isValidLanguageCode(ok), isTrue, reason: ok);
      }
      for (final bad in ['', 'English', 'EN', 'e', 'en_US']) {
        expect(isValidLanguageCode(bad), isFalse, reason: bad);
      }
    });
  });

  group('translation contributions', () {
    const t = SongTranslation(language: 'en', lines: {'ሰላም ለዚህ ቤት': 'Peace'});

    test('the payload round trips', () {
      const c = Contribution.translation(songId: 'selam', translation: t);
      expect(
        Contribution.fromPayload(
          ContributionKind.translation,
          c.toPayload(),
          songId: 'selam',
        ),
        c,
      );
    });

    test('rules: language, blank, a line of the song', () {
      List<ContributionError> errors(SongTranslation t) => contributionErrors(
        Contribution.translation(songId: 'selam', translation: t),
        currentSong: _song,
      );
      expect(errors(t), isEmpty);
      expect(
        errors(
          const SongTranslation(
            language: 'English',
            lines: {'ሰላም ለዚህ ቤት': 'P'},
          ),
        ),
        [ContributionError.badLanguage],
      );
      expect(
        errors(const SongTranslation(language: 'en', lines: {'other': 'P'})),
        [ContributionError.emptyTranslation],
      );
      expect(
        errors(
          const SongTranslation(language: 'en', lines: {'ሰላም ለዚህ ቤት': ' '}),
        ),
        contains(ContributionError.badPayload),
      );
    });

    test('a draft sends only the song\'s lines, and saves its translation', () {
      final draft = ContributionDraft(
        kind: ContributionKind.translation,
        songId: 'selam',
        song: _song,
        translations: [t.withLine('gone', 'Gone')],
        translationLanguage: 'en',
      );
      expect(draft.toContribution().translation, t);
      expect(ContributionDraft.fromJson(draft.toJson()), draft);
    });

    test('a draft keeps every language; switching keeps the others', () {
      var draft = const ContributionDraft(
        kind: ContributionKind.translation,
        songId: 'selam',
        song: _song,
        translations: [t],
        translationLanguage: 'en',
      );
      draft = draft.copyWith(
        translation: const SongTranslation(language: 'om'),
      );
      expect(draft.translation, const SongTranslation(language: 'om'));
      expect(draft.translatedLanguages, [t], reason: 'English is kept');
      draft = draft.copyWith(
        translation: draft.translation!.withLine('ሰላም ለዚህ ቤት', 'Nagaa'),
      );
      expect(draft.translatedLanguages.map((t) => t.language), ['en', 'om']);
      expect(draft.translationContribution('en').translation, t);
      expect(ContributionDraft.fromJson(draft.toJson()), draft);
    });

    test('a draft saved with one translation still reads', () {
      final read = ContributionDraft.fromJson({
        'format': 1,
        'kind': 'translation',
        'song': _song.toJson(),
        'translation': t.toJson(),
      });
      expect(read.translation, t);
    });

    test('song documents carry translations', () {
      const doc = SongDocument(song: _song, translations: [t]);
      final read = SongDocument.fromJson(doc.toJson());
      expect(read.translation('en'), t);
      expect(read.translation('am'), isNull);
      expect(
        const SongDocument(song: _song).toJson(),
        isNot(contains('translations')),
      );
    });
  });
}
