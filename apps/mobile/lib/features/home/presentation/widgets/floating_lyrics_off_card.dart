import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/preferences_provider.dart';
import '../../../../app/routes.dart';
import '../../../../app/theme/zema_colors.dart';
import '../../../../app/theme/zema_spacing.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../detection/application/detection_providers.dart';
import '../../../detection/application/detection_settings.dart';
import '../../../detection/application/lyrics_overlay_sync.dart';

/// Whether the user put [FloatingLyricsOffCard] away.
final floatingLyricsOffDismissedProvider =
    NotifierProvider<FloatingLyricsOffDismissed, bool>(
      FloatingLyricsOffDismissed.new,
    );

class FloatingLyricsOffDismissed extends Notifier<bool> {
  static const key = 'detection.offCardDismissed';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(key) ?? false;

  Future<void> dismiss() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(key, true);
  }
}

/// Home, when lyrics over other apps are on but a permission they need is
/// missing: nothing would float, without a word. Goes away for good with
/// Not now.
class FloatingLyricsOffCard extends ConsumerStatefulWidget {
  const FloatingLyricsOffCard({super.key});

  @override
  ConsumerState<FloatingLyricsOffCard> createState() =>
      _FloatingLyricsOffCardState();
}

class _FloatingLyricsOffCardState extends ConsumerState<FloatingLyricsOffCard> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => ref
      ..invalidate(detectionAccessProvider)
      ..invalidate(overlayAccessProvider),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(otherAppsSupportedProvider) ||
        ref.watch(floatingLyricsOffDismissedProvider) ||
        ref.watch(detectionSettingsProvider).value?.enabled != true) {
      return const SizedBox.shrink();
    }
    final access = ref.watch(detectionAccessProvider).value;
    final overlay = ref.watch(overlayAccessProvider).value;
    if (access != false && overlay != false) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(
        ZemaSpacing.screenSide,
        16,
        ZemaSpacing.screenSide,
        0,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(ZemaRadius.small),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.homeFloatingOffTitle, style: text.titleSmall),
          const SizedBox(height: 4),
          Text(
            l10n.homeFloatingOffBody,
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: () =>
                    unawaited(context.push<void>(AppRoutes.detectionSettings)),
                child: Text(l10n.homeFloatingOffSetUp),
              ),
              TextButton(
                onPressed: () => unawaited(
                  ref
                      .read(floatingLyricsOffDismissedProvider.notifier)
                      .dismiss(),
                ),
                child: Text(l10n.actionNotNow),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
