import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zema_core/zema_core.dart';

import '../../../app/crash_log.dart';
import '../../../app/theme/zema_colors.dart';
import '../../../app/theme/zema_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/random_uuid.dart';
import '../application/feedback_sender.dart';

/// Send feedback (from Settings → About): what it's about, a message and an
/// optional email or phone for a reply. Sent to the moderators' Feedback page;
/// offline, the message stays here to try again.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _message = TextEditingController();
  final _contact = TextEditingController();

  /// Kept between tries, so a try whose answer was lost is stored once.
  final _feedbackId = randomUuid();
  FeedbackKind? _kind;
  var _sending = false;
  var _withCrash = true;

  @override
  void initState() {
    super.initState();
    _message.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _message.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _send(
    FeedbackKind kind,
    CrashLog? crashes,
    String? crash,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    final contact = _contact.text.trim();
    final outcome = await ref
        .read(feedbackSenderProvider)
        .send(
          kind: kind,
          message: _message.text.trim(),
          contact: contact.isEmpty ? null : contact,
          feedbackId: _feedbackId,
          crash: _withCrash ? crash : null,
        );
    if (outcome == FeedbackOutcome.sent) crashes?.clear();
    if (!mounted) return;
    setState(() => _sending = false);
    final text = switch (outcome) {
      FeedbackOutcome.sent => l10n.feedbackSent,
      FeedbackOutcome.offline => l10n.feedbackOffline,
      FeedbackOutcome.limited => l10n.feedbackLimited,
      FeedbackOutcome.failed => l10n.feedbackFailed,
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    if (outcome == FeedbackOutcome.sent) navigator.pop();
  }

  Future<void> _showCrash(String crash) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context).feedbackCrash),
      content: SingleChildScrollView(child: SelectableText(crash)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.zemaColors;
    final textTheme = Theme.of(context).textTheme;
    final kind = _kind;
    final crashes = ref.watch(crashLogProvider).value;
    final crash = crashes?.read();
    final ready = kind != null && _message.text.trim().isNotEmpty && !_sending;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsFeedback)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ZemaSpacing.screenSide,
            8,
            ZemaSpacing.screenSide,
            24,
          ),
          children: [
            Text(
              l10n.feedbackKindPrompt,
              style: textTheme.titleSmall?.copyWith(color: colors.text),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (value, label) in [
                  (FeedbackKind.problem, l10n.feedbackKindProblem),
                  (FeedbackKind.idea, l10n.feedbackKindIdea),
                  (FeedbackKind.other, l10n.feedbackKindOther),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: kind == value,
                    onSelected: _sending
                        ? null
                        : (_) => setState(() => _kind = value),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _message,
              enabled: !_sending,
              textCapitalization: TextCapitalization.sentences,
              minLines: 5,
              maxLines: 10,
              maxLength: maxFeedbackLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              decoration: InputDecoration(
                labelText: l10n.feedbackMessage,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _contact,
              enabled: !_sending,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              maxLength: maxContactLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              decoration: InputDecoration(
                labelText: l10n.feedbackContact,
                border: const OutlineInputBorder(),
                counterText: '',
              ),
            ),
            if (crash != null) ...[
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _withCrash,
                onChanged: _sending
                    ? null
                    : (on) => setState(() => _withCrash = on ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.feedbackCrash),
                subtitle: Text(l10n.feedbackCrashNote),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => unawaited(_showCrash(crash)),
                  child: Text(l10n.feedbackCrashShow),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.feedbackPrivacyNote,
              style: textTheme.bodySmall?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: ready
                    ? () => unawaited(_send(kind, crashes, crash))
                    : null,
                child: _sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.feedbackSend),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
