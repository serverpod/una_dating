import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';

/// Share, block and report: the end of every profile.
class SafetyActions extends StatelessWidget {
  const SafetyActions({required this.profile, super.key});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const UnaDivider(),
        SizedBox(height: theme.layoutTheme.gap(GapSize.sm)),
        UnaButton.ghost(
          leading: const PhosphorIcon(PhosphorIconsRegular.shareNetwork),
          onPressed: () => showDemoToast(
            context,
            'Link to ${profile.name}’s profile copied',
          ),
          child: Text('Share ${profile.name}’s profile'),
        ),
        UnaButton.ghost(
          leading: const PhosphorIcon(PhosphorIconsRegular.prohibit),
          onPressed: () => confirmBlock(context, profile),
          child: Text('Block ${profile.name}'),
        ),
        UnaButton.ghost(
          leading: PhosphorIcon(
            PhosphorIconsRegular.flag,
            color: theme.colorScheme.destructive,
          ),
          onPressed: () => showReport(context, profile),
          child: Text(
            'Report ${profile.name}',
            style: TextStyle(color: theme.colorScheme.destructive),
          ),
        ),
      ],
    );
  }
}

/// Asks before blocking [profile], then blocks: they leave the deck, your
/// matches and your conversations.
Future<void> confirmBlock(BuildContext context, Profile profile) async {
  final session = context.datingNow;
  final ok = await showUnaDialog<bool>(
    context: context,
    builder: (context) => UnaDialog(
      title: Text('Block ${profile.name}?'),
      description: Text(
        '${profile.name} will not see your profile or be able to message you, '
        'and will not be told you blocked them. You can unblock them in '
        'Settings.',
      ),
      actions: [
        UnaButton.outline(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        UnaButton.destructive(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Block'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  session.block(profile);
  Navigator.of(context).popUntil((route) => route.isFirst);
  showDatingToast(
    context,
    '${profile.name} is blocked',
    variant: UnaToastVariant.success,
    actionLabel: 'Undo',
    onAction: () => session.unblock(profile),
  );
}

const _reasons = [
  'Fake profile or scam',
  'Inappropriate messages',
  'Inappropriate photos',
  'Under 18',
  'Someone is in danger',
  'Something else',
];

/// The report flow: a reason, a note, and a block that comes with it.
Future<void> showReport(BuildContext context, Profile profile) =>
    showFlow<void>(
      context,
      title: 'Report ${profile.name}',
      description:
          'Reports are confidential. ${profile.name} will not know it was you.',
      builder: (context) => _ReportForm(profile: profile),
    );

class _ReportForm extends StatefulWidget {
  const _ReportForm({required this.profile});

  final Profile profile;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  String? _reason;
  var _block = true;

  void _submit() {
    final session = context.datingNow;
    final navigator = Navigator.of(context);
    if (_block) session.block(widget.profile);
    navigator.popUntil((route) => route.isFirst);
    showDatingToast(
      navigator.context,
      'Thanks for telling us',
      description: 'Our safety team reviews every report within 24 hours.',
      variant: UnaToastVariant.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        UnaRadioGroup<String>(
          value: _reason,
          onChanged: (value) => setState(() => _reason = value),
          child: UnaListSection(
            children: [
              for (final reason in _reasons)
                UnaRadioListTile<String>(value: reason, title: Text(reason)),
            ],
          ),
        ),
        SizedBox(height: theme.layoutTheme.gap(GapSize.md)),
        const UnaTextarea(
          placeholder: Text('Anything else we should know? (optional)'),
          minHeight: 88,
        ),
        SizedBox(height: theme.layoutTheme.gap(GapSize.sm)),
        UnaCheckboxListTile(
          value: _block,
          onChanged: (value) => setState(() => _block = value ?? false),
          title: Text('Also block ${widget.profile.name}'),
        ),
        SizedBox(height: theme.layoutTheme.gap(GapSize.md)),
        UnaButton.destructive(
          onPressed: _reason == null ? null : _submit,
          child: const Text('Send report'),
        ),
      ],
    );
  }
}
