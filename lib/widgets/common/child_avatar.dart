import 'package:flutter/material.dart';
import 'package:parenting_pulse/core/constants/theme.dart';
import 'package:parenting_pulse/core/models/child_profile.dart';

const List<LinearGradient> _avatarGradients = [
  AppTheme.coralGradient,
  AppTheme.sageGradient,
  AppTheme.sunGradient,
  AppTheme.skyGradient,
  AppTheme.lilacGradient,
];

class ChildAvatar extends StatelessWidget {
  final ChildProfile child;
  final double size;

  const ChildAvatar({super.key, required this.child, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final gradient =
        _avatarGradients[child.colorIndex % _avatarGradients.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: gradient,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(child.emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}
