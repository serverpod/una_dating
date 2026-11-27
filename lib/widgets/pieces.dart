import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';

/// Starts loading the photographs [assets] into the image cache, so a
/// [RevealImage] of one is simply there when it is built.
void precachePhotos(BuildContext context, Iterable<String> assets) {
  for (final asset in assets) {
    unawaited(RevealImage.precache(context, AssetImage(asset)));
  }
}

/// A person's portrait in a circle, with an optional ring of the brand
/// gradient (a new match, someone online).
class PersonAvatar extends StatelessWidget {
  const PersonAvatar(
    this.profile, {
    this.size = 40,
    this.ring = false,
    this.online = false,
    super.key,
  });

  final Profile profile;
  final double size;

  /// A ring of the brand gradient around the portrait.
  final bool ring;

  /// A green dot at the lower end corner.
  final bool online;

  @override
  Widget build(BuildContext context) => PhotoAvatar(
    profile.avatar,
    initials: profile.initials,
    size: size,
    ring: ring,
    online: online,
  );
}

/// A portrait from [asset] in a circle; see [PersonAvatar].
class PhotoAvatar extends StatelessWidget {
  const PhotoAvatar(
    this.asset, {
    required this.initials,
    this.size = 40,
    this.ring = false,
    this.online = false,
    super.key,
  });

  final String asset;
  final String initials;
  final double size;
  final bool ring;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget avatar = Avatar(
      asset,
      size: Size.square(ring ? size - 6 : size),
      fallback: Text(initials),
    );
    if (ring) {
      avatar = Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: brandGradient,
        ),
        child: Container(
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.background,
          ),
          child: avatar,
        ),
      );
    }
    if (!online) return avatar;
    final dot = (size * .26).clamp(9.0, 16.0);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          avatar,
          PositionedDirectional(
            end: size * .02,
            bottom: size * .02,
            child: Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: likeColor,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.background, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The blue seal of a verified profile.
class VerifiedSeal extends StatelessWidget {
  const VerifiedSeal({this.size = 20, this.onImage = false, super.key});

  final double size;
  final bool onImage;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Photo verified',
    child: PhosphorIcon(
      PhosphorIconsFill.sealCheck,
      size: size,
      color: onImage ? const Color(0xFF7CC4FF) : superColor,
    ),
  );
}

/// [child] painted in the brand gradient: a headline, an icon.
class GradientMask extends StatelessWidget {
  const GradientMask({
    required this.child,
    this.gradient = brandGradient,
    super.key,
  });

  final Widget child;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.srcIn,
    shaderCallback: gradient.createShader,
    child: child,
  );
}

/// A pill of the brand gradient: the app's one loud call to action (send
/// a message, get Gold).
class GradientButton extends StatelessWidget {
  const GradientButton({
    required this.label,
    required this.onPressed,
    this.leading,
    this.gradient = brandGradient,
    this.expand = false,
    this.height = 48,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Gradient gradient;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const white = Color(0xFFFFFFFF);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      semanticContainer: true,
      builder: (context, states) {
        final hovered = states.contains(WidgetState.hovered);
        return FocusRing(
          visible: states.contains(WidgetState.focused),
          borderRadius: theme.radii.full,
          child: AnimatedOpacity(
            opacity: onPressed == null ? theme.disabledOpacity : 1,
            duration: Motion.of(context).fast,
            child: Container(
              height: height,
              constraints: BoxConstraints(
                minWidth: expand ? double.infinity : 0,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: theme.radii.full,
                boxShadow: [
                  BoxShadow(
                    color: (gradient.colors[1]).withValues(
                      alpha: hovered ? .45 : .32,
                    ),
                    blurRadius: hovered ? 22 : 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: IconTheme.merge(
                data: const IconThemeData(color: white, size: 18),
                child: Row(
                  mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.p.copyWith(
                          color: white,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A heading over a group, with an optional trailing action.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.large.copyWith(
              color: theme.colorScheme.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// A toast with an optional action that dismisses it.
void showDatingToast(
  BuildContext context,
  String title, {
  String? description,
  ToastVariant variant = ToastVariant.neutral,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final toaster = Toaster.of(context);
  late final Object id;
  id = toaster.show(
    Toast(
      variant: variant,
      title: Text(title),
      description: description == null ? null : Text(description),
      action: actionLabel == null
          ? null
          : Button.outline(
              size: ButtonSize.sm,
              onPressed: () {
                toaster.dismiss(id);
                onAction?.call();
              },
              child: Text(actionLabel),
            ),
    ),
  );
}

/// "This is a demo": the answer of a control with nowhere real to go.
void showDemoToast(BuildContext context, String title, {String? description}) =>
    showDatingToast(
      context,
      title,
      description:
          description ?? 'Una Dating is a demo: nothing leaves the app.',
    );

/// Opens a flow — reporting someone, editing a prompt, choosing a plan — as
/// a sheet on a phone and a dialog on a desktop. [builder] builds the
/// content; the flow closes itself with `Navigator.pop`.
Future<T?> showFlow<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  String? description,
  double maxWidth = 480,
  List<Widget> Function(BuildContext context)? actions,
}) {
  final theme = Theme.of(context);
  if (theme.formFactor == FormFactor.mobile) {
    return showSheet<T>(
      context: context,
      builder: (context) => Sheet(
        title: Text(title),
        description: description == null ? null : Text(description),
        detents: const [SheetDetent.content],
        actions: actions?.call(context) ?? const [],
        child: builder(context),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      title: Text(title),
      description: description == null ? null : Text(description),
      showCloseButton: true,
      style: DialogTheme(constraints: BoxConstraints(maxWidth: maxWidth)),
      actions: actions?.call(context) ?? const [],
      child: builder(context),
    ),
  );
}

/// A button's label that shrinks with an ellipsis when the button is given
/// less room than the label needs (a button in an `Expanded`): `Button`
/// lays its label out at its natural width.
class ButtonLabel extends StatelessWidget {
  const ButtonLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Flexible(
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
    ),
  );
}

/// "2 h", "Yesterday", "Mon": how long ago a message was sent.
String ago(DateTime date) {
  final difference = DateTime.now().difference(date);
  if (difference.inMinutes < 1) return 'Now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} min';
  if (difference.inHours < 24) return '${difference.inHours} h';
  if (difference.inDays == 1) return 'Yesterday';
  if (difference.inDays < 7) {
    return const [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ][date.weekday - 1];
  }
  return '${date.day}/${date.month}';
}

/// "14:05": a time of day.
String clock(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
