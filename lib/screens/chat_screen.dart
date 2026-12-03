import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/screens/profile_page.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';
import 'package:una_dating/widgets/safety.dart';

/// Opens the conversation with [match]: beside the panel on a desktop, as a
/// page of its own on a phone.
void openChat(BuildContext context, Match match) {
  context.datingNow.markRead(match);
  // Their profile is beside the conversation on a desktop and a tap away
  // on a phone.
  precachePhotos(context, match.profile.photos);
  if (isWideShell(context)) {
    destinationProvider.of(context).value = Destination.messages;
    openThreadProvider.of(context).value = match.profile.id;
    Navigator.of(context).popUntil((route) => route.isFirst);
    return;
  }
  context.pushPage<void>((context) => ChatPage(match: match));
}

/// A conversation as a page of its own, on a phone.
class ChatPage extends StatelessWidget {
  const ChatPage({required this.match, super.key});

  final Match match;

  @override
  Widget build(BuildContext context) {
    return UnaScaffold(
      appBar: UnaAppBar(
        title: _Title(match: match),
        actions: [_ThreadMenu(match: match)],
      ),
      // The composer rides the keyboard; the messages scroll under it.
      footer: ColoredBox(
        color: UnaTheme.of(context).colorScheme.background,
        child: SafeArea(top: false, child: ChatComposer(match: match)),
      ),
      body: ChatMessages(match: match, underBars: true),
    );
  }
}

/// Who the conversation is with: portrait, name and whether they are about.
class _Title extends StatelessWidget {
  const _Title({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final profile = match.profile;
    return Pressable(
      onPressed: () => openProfile(context, profile),
      semanticLabel: 'Open ${profile.name}’s profile',
      builder: (context, states) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PersonAvatar(profile, size: 34, online: profile.online),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.p.copyWith(
                          color: theme.colorScheme.foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (profile.verified) ...[
                      const Gap.xs(),
                      const VerifiedSeal(size: 16),
                    ],
                  ],
                ),
                Text(
                  context.dating.isTyping(match)
                      ? 'typing…'
                      : profile.online
                      ? 'Online now'
                      : profile.lastActive,
                  maxLines: 1,
                  style: theme.textTheme.caption.copyWith(
                    color: profile.online || context.dating.isTyping(match)
                        ? likeColor
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// View profile, video call, unmatch, block and report.
class _ThreadMenu extends StatelessWidget {
  const _ThreadMenu({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final profile = match.profile;
    return UnaDropdownMenu(
      items: [
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.userCircle),
          onPressed: () => openProfile(context, profile),
          child: const Text('View profile'),
        ),
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.videoCamera),
          onPressed: () => showDemoToast(
            context,
            'Video date with ${profile.name}',
            description: 'A demo: there is no call behind it.',
          ),
          child: const Text('Video date'),
        ),
        const UnaMenuDivider(),
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.heartBreak),
          onPressed: () => _confirmUnmatch(context, match),
          child: const Text('Unmatch'),
        ),
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.prohibit),
          onPressed: () => confirmBlock(context, profile),
          child: const Text('Block'),
        ),
        UnaMenuItem(
          leading: const PhosphorIcon(PhosphorIconsRegular.flag),
          destructive: true,
          onPressed: () => showReport(context, profile),
          child: const Text('Report'),
        ),
      ],
      builder: (context, controller, _) => UnaIconButton.ghost(
        icon: const PhosphorIcon(PhosphorIconsRegular.dotsThreeOutline),
        semanticLabel: 'More',
        onPressed: controller.toggle,
      ),
    );
  }
}

Future<void> _confirmUnmatch(BuildContext context, Match match) async {
  final session = context.datingNow;
  final ok = await showUnaDialog<bool>(
    context: context,
    builder: (context) => UnaDialog(
      title: Text('Unmatch ${match.profile.name}?'),
      description: const Text(
        'The conversation goes for both of you, and you will not see each '
        'other again.',
      ),
      actions: [
        UnaButton.outline(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        UnaButton.destructive(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Unmatch'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  session.unmatch(match);
  openThreadProvider.of(context).value = null;
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// A conversation in a pane, on a desktop: its own bar, the messages and
/// the composer under them.
///
/// A phone's page ([ChatPage]) has an app bar instead and puts the
/// composer in its scaffold's footer, which rides the keyboard.
class ChatView extends StatelessWidget {
  const ChatView({required this.match, super.key});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gap = theme.layoutTheme.gap(GapSize.md);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gap, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _Title(match: match),
                ),
              ),
              _ThreadMenu(match: match),
            ],
          ),
        ),
        const UnaDivider(margin: EdgeInsets.zero),
        Expanded(child: ChatMessages(match: match)),
        ChatComposer(match: match),
      ],
    );
  }
}

/// A conversation's messages, the typing bubble and the read receipts.
class ChatMessages extends StatelessWidget {
  const ChatMessages({required this.match, this.underBars = false, super.key});

  final Match match;

  /// Whether this is a scaffold's body, with the app bar and the composer
  /// laid over its ends: the messages then keep clear of both, and scroll
  /// under them.
  final bool underBars;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final messages = match.messages;
    final typing = session.isTyping(match);
    final gap = theme.layoutTheme.gap(GapSize.md);
    // A padding of our own replaces the chat list's insets for the bars a
    // scaffold lays over its body, as a `ListView`'s does: their heights go
    // in with it.
    final bars = underBars ? MediaQuery.paddingOf(context) : EdgeInsets.zero;
    final lastMine = messages.lastWhere(
      (m) => m.fromMe,
      orElse: () => Message(id: -1, fromMe: true, sentAt: DateTime(0)),
    );
    if (match.unread) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.datingNow.markRead(match);
      });
    }
    if (messages.isEmpty && !typing) {
      return Padding(
        padding: EdgeInsets.only(top: bars.top, bottom: bars.bottom),
        child: _EmptyThread(
          match: match,
          onPick: (text) => context.datingNow.send(match, text: text),
        ),
      );
    }
    return UnaChatList<Message>(
      messages: messages,
      idOf: (m) => m.id,
      sameGroup: (a, b) =>
          a.fromMe == b.fromMe && b.sentAt.difference(a.sentAt).inMinutes < 20,
      directionOf: (m) => m.fromMe
          ? UnaChatBubbleDirection.outgoing
          : UnaChatBubbleDirection.incoming,
      padding: EdgeInsets.fromLTRB(
        gap,
        gap + bars.top,
        gap,
        gap + bars.bottom,
      ),
      header: _MatchedHeader(match: match),
      footer: typing
          ? Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PersonAvatar(match.profile, size: 28),
                  const Gap.sm(),
                  const UnaChatBubble(
                    direction: UnaChatBubbleDirection.incoming,
                    child: UnaTypingIndicator(),
                  ),
                ],
              ),
            )
          : null,
      itemBuilder: (context, item) => _MessageRow(
        match: match,
        item: item,
        receipt: item.message.id == lastMine.id
            ? (lastMine.read ? 'Read' : 'Sent')
            : null,
      ),
    );
  }
}

/// The composer of a conversation: stickers, a photo, the field and Send.
///
/// On a phone it is the page's `UnaScaffold.footer`, on the page's own
/// colour, so it rides the keyboard and the messages pass under it.
class ChatComposer extends StatefulWidget {
  const ChatComposer({required this.match, super.key});

  final Match match;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send({String? photo, String? sticker}) {
    final value = _text.text.trim();
    if (photo == null && sticker == null && value.isEmpty) return;
    context.datingNow.send(
      widget.match,
      text: photo == null && sticker == null ? value : null,
      photo: photo,
      sticker: sticker,
    );
    if (photo == null && sticker == null) {
      _text.clear();
      _focus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final session = context.dating;
    final match = widget.match;
    final gap = theme.layoutTheme.gap(GapSize.md);
    return Padding(
      padding: EdgeInsets.fromLTRB(gap, 8, gap, gap),
      child: Row(
        children: [
          _StickerButton(onPick: (s) => _send(sticker: s)),
          UnaIconButton.ghost(
            icon: PhosphorIcon(PhosphorIconsRegular.image, color: scheme.tint),
            semanticLabel: 'Send a photo',
            onPressed: () => _send(
              photo: session
                  .myPhotos[match.messages.length % session.myPhotos.length],
            ),
          ),
          const Gap.xs(),
          Expanded(
            child: UnaTextField(
              controller: _text,
              focusNode: _focus,
              placeholder: const Text('Type a message'),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              // A phone's browser unfocuses a field on a tap outside it,
              // Send included: there the keyboard stays until the list is
              // dragged.
              onTapOutside: theme.formFactor == FormFactor.mobile
                  ? (_) {}
                  : null,
              decoration: UnaDecoration(
                color: scheme.muted,
                border: UnaBorder.all(
                  color: const Color(0x00000000),
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
          ),
          const Gap.sm(),
          _SendButton(
            enabled: _text.text.trim().isNotEmpty,
            onPressed: () => _send(),
          ),
        ],
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Pressable(
      onPressed: enabled ? onPressed : null,
      semanticLabel: 'Send',
      semanticContainer: true,
      pressScale: .9,
      builder: (context, states) => FocusRing(
        visible: states.contains(WidgetState.focused),
        borderRadius: theme.radii.full,
        child: AnimatedContainer(
          duration: Motion.of(context).normal,
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: enabled ? brandGradient : null,
            color: enabled ? null : theme.colorScheme.muted,
          ),
          child: Center(
            child: PhosphorIcon(
              PhosphorIconsFill.paperPlaneRight,
              size: 18,
              color: enabled
                  ? const Color(0xFFFFFFFF)
                  : theme.colorScheme.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}

/// A popover of stickers.
class _StickerButton extends StatefulWidget {
  const _StickerButton({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  State<_StickerButton> createState() => _StickerButtonState();
}

class _StickerButtonState extends State<_StickerButton> {
  final _controller = UnaPopoverController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = UnaTheme.of(context).colorScheme;
    return UnaPopover(
      controller: _controller,
      builder: (context) => SizedBox(
        width: 232,
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final s in stickers)
              Pressable(
                onPressed: () {
                  _controller.close();
                  widget.onPick(s);
                },
                semanticLabel: 'Send $s',
                pressScale: .85,
                builder: (context, states) => Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: states.contains(WidgetState.hovered)
                        ? scheme.muted
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(s, style: const TextStyle(fontSize: 30)),
                ),
              ),
          ],
        ),
      ),
      child: UnaIconButton.ghost(
        icon: PhosphorIcon(PhosphorIconsRegular.smiley, color: scheme.tint),
        semanticLabel: 'Stickers',
        onPressed: _controller.toggle,
      ),
    );
  }
}

/// "You matched with Nadia 2 days ago", over the first message.
class _MatchedHeader extends StatelessWidget {
  const _MatchedHeader({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final days = DateTime.now().difference(match.matchedAt).inDays;
    final when = days == 0
        ? 'today'
        : days == 1
        ? 'yesterday'
        : '$days days ago';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Column(
        children: [
          PersonAvatar(match.profile, size: 64, ring: true),
          const Gap.sm(),
          Text(
            'You matched with ${match.profile.name} $when',
            textAlign: TextAlign.center,
            style: theme.textTheme.caption,
          ),
        ],
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.match, required this.item, this.receipt});

  final Match match;
  final UnaChatListItem<Message> item;

  /// "Sent" or "Read", under the last message of yours.
  final String? receipt;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final message = item.message;
    final mine = message.fromMe;
    Widget content;
    if (message.sticker != null) {
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          message.sticker!,
          style: const TextStyle(fontSize: 56, height: 1.1),
        ),
      );
    } else if (message.photo != null) {
      content = ClipRRect(
        borderRadius: theme.radii.xl2,
        child: UnaRevealImage.asset(
          message.photo!,
          width: 200,
          height: 250,
          fit: BoxFit.cover,
        ),
      );
    } else {
      content = UnaChatBubble(
        direction: mine
            ? UnaChatBubbleDirection.outgoing
            : UnaChatBubbleDirection.incoming,
        showTail: item.isLastInGroup,
        color: mine ? scheme.primary : null,
        foregroundColor: mine ? scheme.primaryForeground : null,
        child: Text(message.text ?? ''),
      );
    }
    final showTime =
        item.previous == null ||
        message.sentAt.difference(item.previous!.sentAt).inMinutes > 45;
    return Column(
      crossAxisAlignment: mine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTime)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Center(
              child: Text(
                '${ago(message.sentAt)} · ${clock(message.sentAt)}',
                style: theme.textTheme.caption,
              ),
            ),
          ),
        if (mine)
          content
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 28,
                child: item.isLastInGroup
                    ? PersonAvatar(match.profile, size: 28)
                    : null,
              ),
              const Gap.sm(),
              Flexible(child: content),
            ],
          ),
        if (receipt != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (receipt == 'Read')
                  PhosphorIcon(
                    PhosphorIconsBold.checks,
                    size: 14,
                    color: scheme.tint,
                  ),
                const Gap.xs(),
                Text(receipt!, style: theme.textTheme.caption),
              ],
            ),
          ),
      ],
    );
  }
}

/// A new match with nothing said yet: their portrait and three openers.
class _EmptyThread extends StatelessWidget {
  const _EmptyThread({required this.match, required this.onPick});

  final Match match;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final profile = match.profile;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.lg)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PersonAvatar(profile, size: 104, ring: true),
              const SizedBox(height: 14),
              Text(
                'You matched with ${profile.name}',
                textAlign: TextAlign.center,
                style: theme.textTheme.h3.copyWith(
                  color: theme.colorScheme.foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Gap.xs(),
              Text(
                'Break the ice: you both like ${_shared(context, profile)}.',
                textAlign: TextAlign.center,
                style: theme.textTheme.muted,
              ),
              const SizedBox(height: 20),
              for (final line in icebreakers)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: UnaButton.outline(
                    style: const UnaButtonTheme(width: double.infinity),
                    leading: const Text('💬'),
                    onPressed: () => onPick(line),
                    child: Text(line),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _shared(BuildContext context, Profile profile) {
    final mine = context.dating.myInterests;
    final shared = profile.interests.where(mine.contains).toList();
    if (shared.isEmpty) return profile.interests.first.toLowerCase();
    return shared.take(2).map((s) => s.toLowerCase()).join(' and ');
  }
}
