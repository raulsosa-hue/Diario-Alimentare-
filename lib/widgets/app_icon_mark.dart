import 'package:flutter/material.dart';

class AppIconMark extends StatelessWidget {
  static const brandGreen = Color(0xFF2F6F36);
  final double size;
  final double opacity;
  final bool withBackground;
  final Color? color;

  const AppIconMark({
    super.key,
    this.size = 32,
    this.opacity = 1,
    this.withBackground = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final image = Opacity(
      opacity: opacity,
      child: Image.asset(
        'assets/icons/app_icon_foreground.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        color: color,
        colorBlendMode: BlendMode.srcIn,
        filterQuality: FilterQuality.high,
      ),
    );

    if (!withBackground) return image;

    return Container(
      width: size + 12,
      height: size + 12,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Center(child: image),
    );
  }
}
