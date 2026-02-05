import 'package:flutter/material.dart';

class PressableButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;

  const PressableButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  @override
  State<PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<PressableButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.6,
          child: widget.child,
        ),
      ),
    );
  }
}
