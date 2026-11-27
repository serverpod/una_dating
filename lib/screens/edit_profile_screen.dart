import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';

/// Editing your profile: photographs to reorder by holding and dragging,
/// your bio, prompts, interests and basics, with the profile's strength
/// rising as you go.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.dating;
    final gap = theme.layoutTheme.gap(GapSize.lg);
    final (strength, _) = session.profileStrength;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit profile'),
        actions: [
          Button.ghost(
            onPressed: () {
              Navigator.of(context).pop();
              showDatingToast(
                context,
                'Profile saved',
                variant: ToastVariant.success,
              );
            },
            child: const Text('Done'),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          final insets = MediaQuery.paddingOf(context);
          return ListView(
            padding: EdgeInsets.fromLTRB(
              gap,
              insets.top + gap,
              gap,
              insets.bottom + gap,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Profile strength',
                              style: theme.textTheme.small.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${(strength * 100).round()} %',
                            style: theme.textTheme.small.copyWith(
                              color: theme.colorScheme.tint,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ProgressBar(
                        value: strength,
                        color: theme.colorScheme.tint,
                      ),
                      SizedBox(height: gap),
                      const SectionHeading('Photos'),
                      const SizedBox(height: 4),
                      Text(
                        'Hold a photo and drag it to change the order. The first one is your main photo.',
                        style: theme.textTheme.muted,
                      ),
                      const SizedBox(height: 12),
                      const PhotoGridEditor(),
                      SizedBox(height: gap),
                      const SectionHeading('About me'),
                      const SizedBox(height: 10),
                      Textarea(
                        initialValue: session.myBio,
                        maxLength: 500,
                        showCounter: true,
                        minHeight: 110,
                        placeholder: const Text('A few lines about you'),
                        onChanged: context.datingNow.setBio,
                      ),
                      SizedBox(height: gap),
                      const _Prompts(),
                      SizedBox(height: gap),
                      SectionHeading(
                        'Interests',
                        trailing: Text(
                          '${session.myInterests.length} of 5',
                          style: theme.textTheme.caption,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ChipGroup<String>.multiple(
                        values: session.myInterests,
                        onValuesChanged: (values) {
                          if (values.length > 5) {
                            showDatingToast(
                              context,
                              'Pick up to five interests',
                            );
                            return;
                          }
                          context.datingNow.setInterests(values);
                        },
                        items: [
                          for (final i in allInterests)
                            ChipGroupItem(value: i, label: Text(i)),
                        ],
                      ),
                      SizedBox(height: gap),
                      const SectionHeading('Basics'),
                      const SizedBox(height: 10),
                      const TextField(
                        initialValue: MyProfile.job,
                        leading: PhosphorIcon(PhosphorIconsRegular.briefcase),
                        placeholder: Text('Job title'),
                      ),
                      const SizedBox(height: 10),
                      const TextField(
                        initialValue: MyProfile.city,
                        leading: PhosphorIcon(PhosphorIconsRegular.mapPin),
                        placeholder: Text('Where you live'),
                      ),
                      const SizedBox(height: 10),
                      const _LookingFor(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LookingFor extends StatefulWidget {
  const _LookingFor();

  @override
  State<_LookingFor> createState() => _LookingForState();
}

class _LookingForState extends State<_LookingFor> {
  var _value = 'long';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Looking for',
          style: theme.textTheme.small.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SegmentedControl<String>(
          expand: true,
          value: _value,
          onChanged: (v) => setState(() => _value = v),
          segments: const [
            Segment(value: 'long', label: Text('Long-term')),
            Segment(value: 'short', label: Text('Short-term')),
            Segment(value: 'open', label: Text('Open')),
          ],
        ),
      ],
    );
  }
}

/// Six slots of photographs in three columns: hold one and drag it to a
/// new place, and the others make way.
class PhotoGridEditor extends StatefulWidget {
  const PhotoGridEditor({super.key});

  @override
  State<PhotoGridEditor> createState() => _PhotoGridEditorState();
}

class _PhotoGridEditorState extends State<PhotoGridEditor> {
  String? _dragging;

  @override
  Widget build(BuildContext context) {
    final session = context.dating;
    final photos = session.myPhotos;
    final motion = Motion.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final w = (constraints.maxWidth - spacing * 2) / 3;
        final h = w / .75;
        Offset place(int i) =>
            Offset((i % 3) * (w + spacing), (i ~/ 3) * (h + spacing));
        return SizedBox(
          height: h * 2 + spacing,
          child: Stack(
            children: [
              for (var i = photos.length; i < 6; i++)
                Positioned(
                  left: place(i).dx,
                  top: place(i).dy,
                  width: w,
                  height: h,
                  child: _AddSlot(onPressed: session.addPhoto),
                ),
              for (final (i, photo) in List.of(photos).indexed)
                AnimatedPositioned(
                  key: ValueKey(photo),
                  duration: motion.normal,
                  curve: motion.emphasized,
                  left: place(i).dx,
                  top: place(i).dy,
                  width: w,
                  height: h,
                  child: DragTarget<String>(
                    onWillAcceptWithDetails: (details) {
                      final from = photos.indexOf(details.data);
                      final to = photos.indexOf(photo);
                      if (from != to && from >= 0) {
                        context.datingNow.reorderPhotos(from, to);
                        Haptics.selection(context);
                      }
                      return true;
                    },
                    builder: (context, _, _) => LongPressDraggable<String>(
                      data: photo,
                      delay: const Duration(milliseconds: 220),
                      onDragStarted: () {
                        setState(() => _dragging = photo);
                        Haptics.impact(context, HapticImpact.medium);
                      },
                      onDragEnd: (_) => setState(() => _dragging = null),
                      feedback: SizedBox(
                        width: w,
                        height: h,
                        child: Transform.rotate(
                          angle: .04,
                          child: Transform.scale(
                            scale: 1.06,
                            child: _PhotoSlot(
                              photo: photo,
                              main: false,
                              lifted: true,
                            ),
                          ),
                        ),
                      ),
                      childWhenDragging: _GhostSlot(),
                      child: _PhotoSlot(
                        photo: photo,
                        main: i == 0,
                        onRemove: photos.length > 1 && _dragging == null
                            ? () => context.datingNow.removePhoto(photo)
                            : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  const _PhotoSlot({
    required this.photo,
    required this.main,
    this.onRemove,
    this.lifted = false,
  });

  final String photo;
  final bool main;
  final VoidCallback? onRemove;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const white = Color(0xFFFFFFFF);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: theme.radii.xl,
        boxShadow: [
          BoxShadow(
            color: const Color(0x33000000),
            blurRadius: lifted ? 28 : 8,
            offset: Offset(0, lifted ? 14 : 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: theme.radii.xl,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RevealImage.asset(photo, fit: BoxFit.cover),
            if (main)
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x99000000),
                    borderRadius: theme.radii.full,
                  ),
                  child: Text(
                    'Main',
                    style: theme.textTheme.caption.copyWith(
                      color: white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            if (onRemove != null)
              Positioned(
                top: 6,
                right: 6,
                child: Pressable(
                  onPressed: onRemove,
                  semanticLabel: 'Remove photo',
                  pressScale: .85,
                  builder: (context, states) => Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: states.contains(WidgetState.hovered)
                          ? const Color(0xCC000000)
                          : const Color(0x8C000000),
                    ),
                    child: const Center(
                      child: PhosphorIcon(
                        PhosphorIconsBold.x,
                        size: 14,
                        color: white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GhostSlot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: theme.radii.xl,
        color: theme.colorScheme.muted,
      ),
    );
  }
}

class _AddSlot extends StatelessWidget {
  const _AddSlot({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Pressable(
      onPressed: onPressed,
      semanticLabel: 'Add a photo',
      pressScale: .96,
      builder: (context, states) => Container(
        decoration: BoxDecoration(
          borderRadius: theme.radii.xl,
          color: states.contains(WidgetState.hovered) ? scheme.muted : null,
          border: Border.all(color: scheme.border, width: 1.5),
        ),
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.tint,
            ),
            child: const Center(
              child: PhosphorIcon(
                PhosphorIconsBold.plus,
                size: 18,
                color: Color(0xFFFFFFFF),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Prompts extends StatelessWidget {
  const _Prompts();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.dating;
    final prompts = session.myPrompts;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          'Prompts',
          trailing: Text(
            '${prompts.length} of 3',
            style: theme.textTheme.caption,
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < prompts.length; i++) ...[
          Card(
            onTap: () => _edit(context, i),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(prompts[i].question, style: theme.textTheme.caption),
                      const SizedBox(height: 4),
                      Text(
                        prompts[i].answer,
                        style: theme.textTheme.p.copyWith(
                          color: theme.colorScheme.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.ghost(
                  icon: const PhosphorIcon(PhosphorIconsRegular.trash),
                  semanticLabel: 'Remove prompt',
                  onPressed: () => context.datingNow.removePrompt(i),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (prompts.length < 3)
          Button.outline(
            leading: const PhosphorIcon(PhosphorIconsBold.plus),
            onPressed: () => _edit(context, prompts.length),
            child: const Text('Add a prompt'),
          ),
      ],
    );
  }

  void _edit(BuildContext context, int index) {
    final session = context.datingNow;
    final current = index < session.myPrompts.length
        ? session.myPrompts[index]
        : null;
    showFlow<void>(
      context,
      title: current == null ? 'Add a prompt' : 'Edit your answer',
      builder: (context) => _PromptEditor(
        initial: current,
        onSave: (prompt) => session.setPrompt(index, prompt),
      ),
    );
  }
}

class _PromptEditor extends StatefulWidget {
  const _PromptEditor({required this.onSave, this.initial});

  final Prompt? initial;
  final ValueChanged<Prompt> onSave;

  @override
  State<_PromptEditor> createState() => _PromptEditorState();
}

class _PromptEditorState extends State<_PromptEditor> {
  late var _question = widget.initial?.question ?? allPrompts.first;
  late final _answer = TextEditingController(text: widget.initial?.answer);

  @override
  void initState() {
    super.initState();
    _answer.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final q in allPrompts)
              Chip(
                selected: q == _question,
                onSelected: (_) => setState(() => _question = q),
                label: Text(q),
              ),
          ],
        ),
        SizedBox(height: theme.layoutTheme.gap(GapSize.md)),
        Textarea(
          controller: _answer,
          maxLength: 150,
          showCounter: true,
          minHeight: 88,
          placeholder: const Text('Your answer'),
        ),
        SizedBox(height: theme.layoutTheme.gap(GapSize.md)),
        Button(
          onPressed: _answer.text.trim().isEmpty
              ? null
              : () {
                  widget.onSave(Prompt(_question, _answer.text.trim()));
                  Navigator.of(context).pop();
                },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
