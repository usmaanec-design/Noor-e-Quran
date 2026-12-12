import 'package:flutter/material.dart';

/// Tactile, glossy 3D-style shining icon badge inspired by modern 3D Islamic icon packs.
class Glossy3DIcon extends StatelessWidget {
  final IconData icon;
  final Color topColor;
  final Color bottomColor;
  final double size;
  final double iconSize;
  final double borderRadius;

  const Glossy3DIcon({
    super.key,
    required this.icon,
    required this.topColor,
    required this.bottomColor,
    this.size = 54,
    this.iconSize = 28,
    this.borderRadius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [topColor, bottomColor],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: bottomColor.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: topColor.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Top glossy 3D glass specular highlight
          Positioned(
            top: 3,
            left: 5,
            right: 5,
            height: size * 0.42,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(borderRadius - 3),
                  bottom: Radius.circular(borderRadius),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.46),
                    Colors.white.withValues(alpha: 0.04),
                  ],
                ),
              ),
            ),
          ),
          // Subtle inner bottom rim for 3D depth
          Center(
            child: Icon(
              icon,
              size: iconSize,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
