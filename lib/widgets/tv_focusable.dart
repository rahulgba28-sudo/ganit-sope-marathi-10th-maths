import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Remote-friendly (D-pad / Enter / Select / Touch) focusable wrapper
/// that displays a clear glowing highlight ring for Android TV navigation.
class TvFocusable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final BorderRadius borderRadius;
  final bool autofocus;
  final Color? focusColor;
  final double focusScale;
  final EdgeInsetsGeometry? margin;

  const TvFocusable({
    super.key,
    required this.child,
    this.onPressed,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.autofocus = false,
    this.focusColor,
    this.focusScale = 1.03,
    this.margin,
  });

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ring = widget.focusColor ?? Colors.amber.shade500;
    final content = AnimatedScale(
      scale: _focused ? widget.focusScale : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        margin: widget.margin,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          border: Border.all(
            color: _focused ? ring : Colors.transparent,
            width: 3,
          ),
          boxShadow: _focused
              ? [
                  BoxShadow(
                    color: ring.withValues(alpha: 0.38),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: widget.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: widget.borderRadius,
            onTap: widget.onPressed,
            focusColor: ring.withValues(alpha: 0.14),
            child: widget.child,
          ),
        ),
      ),
    );

    return Focus(
      autofocus: widget.autofocus,
      onFocusChange: (f) {
        if (mounted) setState(() => _focused = f);
      },
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && widget.onPressed != null) {
          final k = event.logicalKey;
          if (k == LogicalKeyboardKey.select ||
              k == LogicalKeyboardKey.enter ||
              k == LogicalKeyboardKey.numpadEnter ||
              k == LogicalKeyboardKey.space ||
              k == LogicalKeyboardKey.gameButtonA) {
            widget.onPressed!();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: content,
    );
  }
}
