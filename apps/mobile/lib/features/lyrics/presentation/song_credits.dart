import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../account/application/profile.dart';
import '../../contribute/application/trust.dart';
import '../../library/presentation/widgets/track_art.dart';
import '../application/track_lyrics.dart';
import '../application/translation_languages.dart';

/// How many faces the credits pill shows.
const creditFaces = 3;

/// The credits of the catalog song a track's lyrics come from; null for
/// lyrics that aren't from the catalog.
final trackCreditsProvider = Provider.autoDispose.family<SongCredits?, int>((
  ref,
  trackId,
) {
  final lyrics = ref.watch(trackLyricsProvider(trackId)).value;
  if (lyrics == null || lyrics.pending || lyrics.localDraftId != null) {
    return null;
  }
  return ref.watch(songCreditsProvider(lyrics.song.id)).value;
});

/// A contributor's round photo, or the first letter of their name.
class ContributorAvatar extends ConsumerWidget {
  const ContributorAvatar({
    super.key,
    required this.contributor,
    required this.size,
  });

  final Contributor contributor;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = contributor.avatarUrl;
    final image = url == null
        ? null
        : ref
              .watch(
                avatarProvider((userId: 'credit-${contributor.id}', url: url)),
              )
              .value;
    final letter = LetterTile(
      label: contributor.name,
      size: size,
      radius: size / 2,
    );
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: image == null
            ? letter
            : ClipOval(
                child: Image.memory(
                  image,
                  fit: BoxFit.cover,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => letter,
                ),
              ),
      ),
    );
  }
}

/// Now Playing's credits: a check when the lyrics are verified and the
/// first contributors' faces; tapping it lists who made what. Nothing for
/// lyrics without credits.
class CreditsPill extends ConsumerWidget {
  const CreditsPill({super.key, required this.trackId, required this.onOpen});

  final int trackId;

  /// Opens [showCreditsSheet] from the right place.
  final void Function(SongCredits credits) onOpen;

  static const _face = 28.0;
  static const _overlap = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final credits = ref.watch(trackCreditsProvider(trackId));
    if (credits == null || credits.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final faces = credits.everyone.take(creditFaces).toList();
    final badges = [
      if (credits.verified)
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: _face,
            child: Icon(Icons.check, size: 18, color: colors.onPrimary),
          ),
        ),
      for (final c in faces)
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.bg, width: 1.5),
          ),
          child: ContributorAvatar(contributor: c, size: _face),
        ),
    ];
    return Tooltip(
      message: l10n.creditsTooltip,
      child: Semantics(
        button: true,
        label: l10n.creditsTooltip,
        child: Material(
          color: colors.text.withValues(alpha: 0.14),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onOpen(credits),
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: SizedBox(
                width: _face + (badges.length - 1) * (_face - _overlap),
                height: _face,
                child: Stack(
                  children: [
                    for (final (i, badge) in badges.indexed)
                      Positioned(left: i * (_face - _overlap), child: badge),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the list of who made each part of a song.
Future<void> showCreditsSheet(BuildContext context, SongCredits credits) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CreditsSheet(credits: credits),
    );

/// Who made the lyrics, the syncs (together) and each translation, with
/// what verified means when the lyrics are.
class CreditsSheet extends ConsumerWidget {
  const CreditsSheet({super.key, required this.credits});

  final SongCredits credits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final languages = ref.watch(translationLanguagesProvider);
    List<Contributor> once(Iterable<PartCredit> parts) {
      final seen = <String>{};
      return [
        for (final part in parts)
          for (final c in part.contributors)
            if (seen.add(c.id)) c,
      ];
    }

    final groups = <(String, List<Contributor>)>[
      (
        l10n.creditsLyrics,
        once(credits.parts.where((p) => p.key == PartKey.lyrics)),
      ),
      (
        l10n.creditsSync,
        once(credits.parts.where((p) => PartKey.recordingOf(p.key) != null)),
      ),
      for (final part in credits.parts)
        if (PartKey.languageOf(part.key) case final code?)
          (
            l10n.creditsTranslation(languageLabel(code, languages)),
            once([part]),
          ),
    ].where((g) => g.$2.isNotEmpty);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          ZemaSpacing.screenSide,
          8,
          ZemaSpacing.screenSide,
          16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.creditsTitle, style: textTheme.titleLarge),
            if (credits.verified) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.verified, color: colors.primaryText),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.creditsVerified,
                      style: textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 32, top: 2),
                child: Text(
                  l10n.creditsVerifiedNote,
                  style: textTheme.bodySmall?.copyWith(color: colors.muted),
                ),
              ),
            ],
            for (final (title, people) in groups) ...[
              const SizedBox(height: 16),
              Text(
                title.toUpperCase(),
                style: textTheme.labelMedium?.copyWith(
                  color: colors.muted,
                  letterSpacing: 1,
                ),
              ),
              for (final c in people)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ContributorAvatar(contributor: c, size: 36),
                  title: Text(c.name),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens the credits sheet; for callers that have no other use for the
/// future.
void openCredits(BuildContext context, SongCredits credits) =>
    unawaited(showCreditsSheet(context, credits));
