import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Movable, Edge-Snapping Glassmorphism "Khushoo / Focus Mode" Floating Button (44x44px).
/// - Draggable anywhere vertically/horizontally; smoothly snaps to left or right edge on release.
/// - Fades to 30% opacity while Focus Mode is active so it never distracts during Quran or Tasbeeh.
/// - Persists edge side and vertical offset in SharedPreferences when enabled in Settings.
class KhushooFocusButton extends StatefulWidget {
  const KhushooFocusButton({super.key});

  @override
  State<KhushooFocusButton> createState() => _KhushooFocusButtonState();
}

class _KhushooFocusButtonState extends State<KhushooFocusButton> {
  static const double _btnSize = 44.0;
  static const double _edgeMargin = 12.0;

  bool _dragging = false;
  double? _dragX;
  double? _dragY;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    if (!appState.focusButtonVisible) {
      return const SizedBox.shrink();
    }

    final media = MediaQuery.of(context);
    final screenW = media.size.width;
    final screenH = media.size.height;
    final topBound = media.padding.top + 68.0;
    final bottomBound = (screenH - media.padding.bottom - _btnSize - 84.0)
        .clamp(topBound + 20.0, screenH - _btnSize - 16.0);

    final restX = appState.focusButtonOnRight
        ? (screenW - _btnSize - _edgeMargin)
        : _edgeMargin;
    final restY = (screenH * appState.focusButtonYFraction)
        .clamp(topBound, bottomBound);

    final currentX = _dragging && _dragX != null
        ? _dragX!.clamp(_edgeMargin, screenW - _btnSize - _edgeMargin)
        : restX;
    final currentY = _dragging && _dragY != null
        ? _dragY!.clamp(topBound, bottomBound)
        : restY;

    final isFocus = appState.isFocusMode;
    final accent = Color(appState.settings.accentColorValue);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedPositioned(
      duration: _dragging
          ? Duration.zero
          : const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      left: currentX,
      top: currentY,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 240),
        opacity: _dragging ? 0.96 : (isFocus ? 0.30 : 0.92),
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            appState.toggleFocusMode();
          },
          onPanStart: (_) {
            setState(() {
              _dragging = true;
              _dragX = restX;
              _dragY = restY;
            });
          },
          onPanUpdate: (details) {
            setState(() {
              _dragX = (_dragX ?? restX) + details.delta.dx;
              _dragY = (_dragY ?? restY) + details.delta.dy;
            });
          },
          onPanEnd: (_) {
            final finalX = _dragX ?? restX;
            final finalY = (_dragY ?? restY).clamp(topBound, bottomBound);
            final snapRight = (finalX + _btnSize / 2) >= (screenW / 2);
            final yFrac = (finalY / screenH).clamp(0.12, 0.88);
            setState(() {
              _dragging = false;
              _dragX = null;
              _dragY = null;
            });
            HapticFeedback.lightImpact();
            appState.saveFocusButtonPosition(
              onRightEdge: snapRight,
              yFraction: yFrac,
            );
          },
          child: Tooltip(
            message: isFocus
                ? 'Exit Khushoo / Focus Mode'
                : 'Khushoo / Focus Mode (خشوع موڈ)',
            child: ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: _btnSize,
                  height: _btnSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isFocus
                          ? [
                              accent.withValues(alpha: 0.72),
                              AppTheme.darken(accent, 0.22).withValues(alpha: 0.72),
                            ]
                          : isDark
                              ? [
                                  const Color(0xFF12362E).withValues(alpha: 0.82),
                                  const Color(0xFF071E19).withValues(alpha: 0.86),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.82),
                                  const Color(0xFFE6F3EE).withValues(alpha: 0.86),
                                ],
                    ),
                    border: Border.all(
                      color: isFocus
                          ? AppColors.gold.withValues(alpha: 0.85)
                          : AppColors.gold.withValues(alpha: 0.65),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.14),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    isFocus
                        ? Icons.fullscreen_exit_rounded
                        : Icons.fullscreen_rounded,
                    size: 21,
                    color: isFocus
                        ? AppColors.goldLight
                        : (isDark ? AppColors.goldLight : accent),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
