import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/sync_player.dart';
import '../data/youtube_sync_player.dart';

/// How high YouTube's player is across the top of a [screen]: 16:9, but
/// never under YouTube's smallest side nor most of a short screen.
double videoPlayerHeight(Size screen) => (screen.width * 9 / 16)
    .clamp(youtubeMinSide, math.max(youtubeMinSide, screen.height * 0.4))
    .toDouble();

/// Why a video doesn't play, for the user.
String videoProblemText(AppLocalizations l10n, VideoProblem problem) =>
    switch (problem) {
      VideoProblem.offline => l10n.contributeVideoOffline,
      VideoProblem.notFound => l10n.contributeVideoNotFound,
      VideoProblem.notEmbeddable => l10n.contributeVideoNotEmbeddable,
      VideoProblem.other => l10n.contributeVideoProblem,
    };
