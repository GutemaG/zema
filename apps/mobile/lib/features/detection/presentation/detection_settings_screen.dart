import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/backend/backend_providers.dart';
import '../../../app/database/database_provider.dart';
import '../../../app/features.dart';
import '../../../app/theme/palette_provider.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/format_bytes.dart';
import '../../identify/application/offline_catalog.dart';
import '../../identify/application/shared_fingerprints.dart';
import '../../lyrics/presentation/lyrics_options_sheet.dart';
import '../../settings/presentation/widgets/choice_picker.dart';
import '../../settings/presentation/widgets/settings_group.dart';
import '../../settings/presentation/widgets/settings_row.dart';
import '../application/detected_song.dart';
import '../application/detection_settings.dart';
import '../data/lyrics_overlay.dart';
import 'battery_steps_sheet.dart';
import 'permissions_group.dart';

class DetectionSettingsScreen extends ConsumerStatefulWidget {
  const DetectionSettingsScreen({super.key});

  @override
  ConsumerState<DetectionSettingsScreen> createState() =>
      _DetectionSettingsScreenState();
}

class _DetectionSettingsScreenState
    extends ConsumerState<DetectionSettingsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The floating lyrics can be styled from their own window too.
    void reload() => ref.invalidate(detectionSettingsProvider);
    _lifecycle = AppLifecycleListener(onResume: reload);
    unawaited(
      Future.microtask(() {
        if (mounted) reload();
      }),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _clear(
    String title,
    String message,
    Future<void> Function() clear,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.detectionClear),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listen = ref.watch(listenEnabledProvider);
    final colors = context.zemaColors;
    final settings = ref.watch(detectionSettingsProvider).value;
    final controller = ref.read(detectionSettingsProvider.notifier);
    final enabled = settings?.enabled ?? false;
    final appearance = settings?.appearance ?? const OverlayAppearance();

    String showAs(OverlayStart start) => switch (start) {
      OverlayStart.bubble => l10n.detectionShowBubble,
      OverlayStart.bar => l10n.detectionShowBar,
      OverlayStart.tap => l10n.detectionShowOnTap,
    };

    String viewName(OverlayView view) => switch (view) {
      OverlayView.focus => l10n.detectionViewFocus,
      OverlayView.list => l10n.detectionViewList,
    };

    final shareFingerprints = ref.watch(shareFingerprintsProvider) ?? false;
    final offlineBudget = ref.watch(offlineBudgetProvider);
    String budgetName(OfflineBudget budget) => switch (budget.megabytes) {
      final megabytes? => l10n.detectionOfflineMegabytes(megabytes),
      null => l10n.detectionOfflineLibraryOnly,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.detectionSettingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          ZemaSpacing.screenSide,
          0,
          ZemaSpacing.screenSide,
          24,
        ),
        children: [
          const PermissionsGroup(),
          SettingsGroup(
            title: l10n.detectionSectionDetection,
            children: [
              SettingsRow(
                label: l10n.detectionEnabled,
                trailing: Switch(
                  value: enabled,
                  onChanged: settings == null
                      ? null
                      : (on) => unawaited(controller.setEnabled(on)),
                ),
                onTap: settings == null
                    ? null
                    : () => unawaited(controller.setEnabled(!enabled)),
              ),
              for (final app in DetectionApp.values)
                SettingsRow(
                  key: ValueKey(app),
                  label: app.label,
                  trailing: Switch(
                    value: settings?.watches(app) ?? false,
                    onChanged: enabled
                        ? (on) => unawaited(controller.setApp(app, on))
                        : null,
                  ),
                  onTap: enabled
                      ? () => unawaited(
                          controller.setApp(app, !settings!.watches(app)),
                        )
                      : null,
                ),
              SettingsRow(
                label: l10n.detectionShowAs,
                value: showAs(appearance.start),
                onTap: settings == null
                    ? null
                    : () async {
                        final picked = await showChoicePicker<OverlayStart>(
                          context,
                          title: l10n.detectionShowAs,
                          options: [
                            for (final start in OverlayStart.values)
                              (start, showAs(start)),
                          ],
                          current: appearance.start,
                        );
                        if (picked != null) {
                          await controller.setAppearance(
                            appearance.copyWith(start: picked),
                          );
                        }
                      },
              ),
            ],
          ),
          SettingsGroup(
            title: l10n.detectionSectionBackground,
            children: [
              SettingsRow(
                label: l10n.detectionBatterySteps,
                onTap: () => unawaited(showBatteryStepsSheet(context)),
              ),
            ],
          ),
          SettingsGroup(
            title: l10n.detectionSectionAppearance,
            children: [
              _Preview(
                appearance: appearance,
                colors: ref.watch(paletteProvider).dark,
              ),
              if (appearance.backgrounds.isNotEmpty)
                _Backgrounds(
                  appearance: appearance,
                  onPick: (id) => unawaited(
                    controller.setAppearance(
                      appearance.copyWith(background: id),
                    ),
                  ),
                ),
              SettingsRow(
                label: l10n.detectionView,
                value: viewName(appearance.view),
                onTap: settings == null
                    ? null
                    : () async {
                        final picked = await showChoicePicker<OverlayView>(
                          context,
                          title: l10n.detectionView,
                          options: [
                            for (final view in OverlayView.values)
                              (view, viewName(view)),
                          ],
                          current: appearance.view,
                        );
                        if (picked != null) {
                          await controller.setAppearance(
                            appearance.copyWith(view: picked),
                          );
                        }
                      },
              ),
              LyricsStepper(
                label: l10n.lyricsTextSize,
                value: '${appearance.textSize.round()}',
                lessTooltip: l10n.lyricsTextSmaller,
                lessIcon: Icons.text_decrease,
                onLess:
                    settings != null &&
                        appearance.textSize > OverlayAppearance.minText
                    ? () => unawaited(
                        controller.setAppearance(
                          appearance.copyWith(
                            textSize: appearance.textSize - 2,
                          ),
                        ),
                      )
                    : null,
                moreTooltip: l10n.lyricsTextLarger,
                moreIcon: Icons.text_increase,
                onMore:
                    settings != null &&
                        appearance.textSize < OverlayAppearance.maxText
                    ? () => unawaited(
                        controller.setAppearance(
                          appearance.copyWith(
                            textSize: appearance.textSize + 2,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
          SettingsGroup(
            title: l10n.detectionSectionMatching,
            children: [
              SettingsRow(
                label: l10n.detectionClearMatches,
                onTap: () => unawaited(
                  _clear(
                    l10n.detectionClearMatchesTitle,
                    l10n.detectionClearMatchesMessage,
                    ref.read(detectedMatchControllerProvider).clearAll,
                  ),
                ),
              ),
            ],
          ),
          if (listen ||
              ref.watch(backendConfigProvider).fingerprintUploads ||
              ref.watch(trackPrintCatalogProvider) != null)
            SettingsGroup(
              title: l10n.detectionSectionIdentification,
              children: [
                if (listen)
                  SettingsRow(
                    label: l10n.detectionOfflineIndex,
                    value: [
                      budgetName(offlineBudget),
                      if (ref.watch(offlineCoverageProvider).value
                          case final coverage?)
                        l10n.detectionOfflineCoverage(
                          coverage.songs,
                          formatBytes(coverage.bytes),
                        ),
                    ].join(' · '),
                    onTap: () async {
                      final picked = await showChoicePicker<OfflineBudget>(
                        context,
                        title: l10n.detectionOfflineIndex,
                        note: l10n.detectionOfflineIndexNote,
                        options: [
                          for (final budget in OfflineBudget.values)
                            (budget, budgetName(budget)),
                        ],
                        current: offlineBudget,
                      );
                      if (picked != null) {
                        await ref
                            .read(offlineBudgetProvider.notifier)
                            .set(picked);
                      }
                    },
                  ),
                if (ref.watch(backendConfigProvider).fingerprintUploads ||
                    ref.watch(trackPrintCatalogProvider) != null)
                  SettingsRow(
                    label: l10n.detectionShareFingerprints,
                    trailing: Switch(
                      value: shareFingerprints,
                      onChanged: (on) => unawaited(
                        ref.read(shareFingerprintsProvider.notifier).set(on),
                      ),
                    ),
                    onTap: () => unawaited(
                      ref
                          .read(shareFingerprintsProvider.notifier)
                          .set(!shareFingerprints),
                    ),
                  ),
                if (listen)
                  SettingsRow(
                    label: l10n.detectionClearListenHistory,
                    onTap: () => unawaited(
                      _clear(
                        l10n.detectionClearListenHistoryTitle,
                        l10n.detectionClearListenHistoryMessage,
                        ref.read(databaseProvider).identifiedDao.clear,
                      ),
                    ),
                  ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZemaSpacing.screenSide,
              16,
              ZemaSpacing.screenSide,
              0,
            ),
            child: Text(
              l10n.detectionPrivacy,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Backgrounds extends StatelessWidget {
  const _Backgrounds({required this.appearance, required this.onPick});

  final OverlayAppearance appearance;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    return Semantics(
      label: l10n.detectionBackground,
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            for (final (i, b) in appearance.backgrounds.indexed)
              Semantics(
                button: true,
                selected: b.id == appearance.background,
                label: l10n.detectionBackgroundNumber(i + 1),
                child: InkResponse(
                  key: ValueKey('background-${b.id}'),
                  radius: 28,
                  onTap: () => onPick(b.id),
                  child: Container(
                    width: 44,
                    height: 44,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [b.from, b.to],
                      ),
                      border: Border.all(
                        color: b.id == appearance.background
                            ? colors.text
                            : colors.line,
                        width: b.id == appearance.background ? 3 : 1,
                      ),
                    ),
                    child: b.id == appearance.background
                        ? Icon(Icons.check, size: 20, color: b.text)
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.appearance, required this.colors});

  final OverlayAppearance appearance;

  /// The floating lyrics' colors, which aren't the screen's in light mode.
  final ZemaColors colors;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ZemaSpacing.screenSide,
      vertical: 8,
    ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            appearance.picked?.from ?? colors.surface,
            appearance.picked?.to ?? colors.surface,
          ],
        ),
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).detectionPreviewLine,
            style: TextStyle(
              color: appearance.picked?.text ?? colors.primaryText,
              fontSize: appearance.textSize * 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context).detectionPreviewNext,
            style: TextStyle(
              color: appearance.picked?.muted ?? colors.muted,
              fontSize: appearance.textSize * 0.8,
            ),
          ),
        ],
      ),
    ),
  );
}
