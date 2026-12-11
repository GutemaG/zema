import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Listening through the microphone: Listen, Keep listening, the quick
/// settings tile, the home screen widget and the floating lyrics' listen
/// button. Off until identifying by sound works; docs/listen-feature.md
/// lists everything to change to turn it back on.
final listenEnabledProvider = Provider<bool>((ref) => false);
