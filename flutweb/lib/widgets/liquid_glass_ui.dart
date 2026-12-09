import 'dart:ui';
import 'package:flutter/material.dart';

class GlassTheme {
  static const Color bgDark = Color(0xFF111215);
  static const Color bgGreyMid = Color(0xFF1D1F25);
  static const Color burgundyDeep = Color(0xFF5C1422);
  static const Color burgundyAccent = Color(0xFF9E2A3F);
  static const Color burgundySoft = Color(0xFFC84B63);
  static const Color greyText = Color(0xFFA6ABB8);
  static const Color glassFill = Color(0x26262930);
  static const Color glassBorder = Color(0x38FFFFFF);
}

class LiquidGlassBackground extends StatelessWidget {
  final Widget child;

  const LiquidGlassBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            GlassTheme.bgDark,
            GlassTheme.bgGreyMid,
            Color(0xFF181518),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            left: -50,
            child: _GlowOrb(
              size: 240,
              color: GlassTheme.burgundyAccent.withValues(alpha: 0.42),
            ),
          ),
          Positioned(
            bottom: -90,
            right: -60,
            child: _GlowOrb(
              size: 270,
              color: GlassTheme.burgundyDeep.withValues(alpha: 0.55),
            ),
          ),
          Positioned(
            top: 240,
            right: -40,
            child: _GlowOrb(
              size: 160,
              color: const Color(0xFF6E7485).withValues(alpha: 0.20),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool tintBurgundy;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.tintBurgundy = false,
  });

  @override
  Widget build(BuildContext context) {
    final baseGradient = tintBurgundy
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              GlassTheme.burgundyAccent.withValues(alpha: 0.34),
              GlassTheme.glassFill,
            ],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withValues(alpha: 0.14),
              GlassTheme.glassFill,
            ],
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: baseGradient,
            border: Border.all(
              color: tintBurgundy
                  ? GlassTheme.burgundySoft.withValues(alpha: 0.45)
                  : GlassTheme.glassBorder,
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class LiquidGlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;

  const LiquidGlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    GlassTheme.burgundyAccent.withValues(alpha: 0.85),
                    GlassTheme.burgundyDeep.withValues(alpha: 0.92),
                  ],
                ),
                border: Border.all(
                  color: GlassTheme.burgundySoft.withValues(alpha: 0.65),
                  width: 1.1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration glassInputDecoration({
  required String label,
  IconData? prefixIcon,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: GlassTheme.greyText),
    prefixIcon: prefixIcon != null
        ? Icon(prefixIcon, color: GlassTheme.burgundySoft)
        : null,
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.06),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: GlassTheme.burgundySoft, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
  );
}

PreferredSizeWidget buildGlassAppBar({
  required String title,
  List<Widget>? actions,
}) {
  return AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    iconTheme: const IconThemeData(color: Colors.white),
    title: Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    ),
    actions: actions,
    flexibleSpace: ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: GlassTheme.bgGreyMid.withValues(alpha: 0.55),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}