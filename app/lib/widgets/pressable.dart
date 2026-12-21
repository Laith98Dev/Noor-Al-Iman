import 'package:material_ui/material_ui.dart';

/// Strong ease-out used for UI motion: cubic-bezier(0.23, 1, 0.32, 1).
const appEaseOut = Cubic(0.23, 1, 0.32, 1);

/// Shrinks its child to 97% while pressed, so taps feel physical.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (widget.enabled && _down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 160),
        curve: appEaseOut,
        child: widget.child,
      ),
    );
  }
}
