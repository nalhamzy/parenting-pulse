import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:parenting_pulse/core/utils/responsive.dart';

class GradientButton extends StatefulWidget {
  final String text;
  final Gradient gradient;
  final Color textColor;
  final VoidCallback onPressed;
  final double? width;
  final IconData? icon;
  final String? emoji;

  const GradientButton({
    super.key,
    required this.text,
    required this.gradient,
    required this.onPressed,
    this.textColor = Colors.white,
    this.width,
    this.icon,
    this.emoji,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final firstColor = (widget.gradient is LinearGradient)
        ? (widget.gradient as LinearGradient).colors.first
        : Colors.black;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 110),
        child: Container(
          width: widget.width,
          padding: EdgeInsets.symmetric(
            vertical: context.s(16),
            horizontal: context.s(20),
          ),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(context.s(16)),
            boxShadow: [
              BoxShadow(
                color: firstColor.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.emoji != null) ...[
                Text(widget.emoji!, style: TextStyle(fontSize: context.s(18))),
                SizedBox(width: context.s(8)),
              ],
              if (widget.icon != null) ...[
                Icon(widget.icon, color: widget.textColor, size: context.s(20)),
                SizedBox(width: context.s(8)),
              ],
              Text(
                widget.text,
                style: TextStyle(
                  color: widget.textColor,
                  fontSize: context.s(15),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
