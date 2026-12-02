import 'package:material_ui/material_ui.dart';

import 'format.dart';
import 'theme.dart';

bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// Fades and slides a child in once. Delay grows with [index] (capped) to
/// give lists a quick staggered entrance. No motion when the system asks for
/// reduced animations.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = (index.clamp(0, 8)) * 35;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 14),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Counts up to [value] when first shown and whenever it changes.
class CountUpText extends StatelessWidget {
  const CountUpText(this.value, {super.key, this.style});
  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return Text('$value', style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text('${v.round()}', style: style),
    );
  }
}

/// Rupee amount that rolls smoothly from its previous value to the new one.
class AnimatedMoney extends StatefulWidget {
  const AnimatedMoney(
    this.paise, {
    super.key,
    this.style,
    this.compact = false,
  });
  final int paise;
  final TextStyle? style;
  final bool compact;
  @override
  State<AnimatedMoney> createState() => _AnimatedMoneyState();
}

class _AnimatedMoneyState extends State<AnimatedMoney> {
  late int _from = widget.paise;
  @override
  void didUpdateWidget(AnimatedMoney old) {
    super.didUpdateWidget(old);
    _from = old.paise;
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) {
      return Text(
        inr(widget.paise, compact: widget.compact),
        style: widget.style,
      );
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.paise),
      tween: Tween(begin: _from.toDouble(), end: widget.paise.toDouble()),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) =>
          Text(inr(v.round(), compact: widget.compact), style: widget.style),
    );
  }
}

/// Gentle scale-down while pressed, for tappable cards.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child});
  final Widget child;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => setState(() => _down = true),
      onPointerUp: (_) => setState(() => _down = false),
      onPointerCancel: (_) => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? .98 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.radius = 24, this.heroTag});
  final String name;
  final double radius;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase())
        .join();
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      child: Text(
        initials,
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: radius * .7),
      ),
    );
    return heroTag == null ? avatar : Hero(tag: heroTag!, child: avatar);
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: t.colorScheme.primaryContainer.withValues(alpha: .6),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: t.colorScheme.primary),
              ),
              const SizedBox(height: 18),
              Text(title, style: t.textTheme.titleMedium),
              if (message != null) ...[
                const SizedBox(height: 6),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (action != null) ...[const SizedBox(height: 18), action!],
            ],
          ),
        ),
      ),
    );
  }
}

void showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(error.toString()),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
}

const kPagePadding = EdgeInsets.symmetric(horizontal: Tokens.gutter);

/// Card with a soft tonal gradient surface (hero / KPI style). Additive.
class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.tint,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = Tokens.radius,
  });
  final Widget child;
  final Color? tint;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: tonalGradient(s, tint: tint),
        borderRadius: r,
        border: Border.all(color: s.outlineVariant.withValues(alpha: .5)),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Small icon-in-tonal-circle plus title, for section headings. Additive.
class IconSectionLabel extends StatelessWidget {
  const IconSectionLabel(this.icon, this.title, {super.key});
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: t.colorScheme.onPrimaryContainer),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary),
        ),
      ],
    );
  }
}
