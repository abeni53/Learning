import 'package:flutter/material.dart';

// =====================================================================
// DAY 46: DESIGN SYSTEMS & CUSTOM ATOMIC WIDGET TOKENS
// ---------------------------------------------------------------------
// Professional mobile teams never hard-code raw colors, padding numbers,
// or border radiuses directly into leaf widgets.
//
// Instead, they use a centralized DESIGN SYSTEM with:
// 1. Spacing Tokens (e.g. Spacing.xs, sm, md, lg, xl).
// 2. Typography Hierarchy (display, title, body, caption).
// 3. ThemeExtensions (Theme.of(context).extension<AppCustomColors>()).
// 4. Atomic Components (Buttons, Chips, Badges with consistent states:
//    idle, hover, pressed, disabled, loading).
//
// In this lesson we explore:
// - Creating ThemeExtension for brand tokens that survive dark mode transitions.
// - Reusable atomic button with dynamic loading & disabled states.
// - Interactive design token visualizer.
// =====================================================================

// --- 1. SPACING TOKENS ---
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

// --- 2. RADIUS TOKENS ---
class AppRadius {
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double pill = 999.0;
}

// --- 3. CUSTOM THEME EXTENSION ---
// ThemeExtensions allow adding custom semantic colors that automatically
// interpolate smoothly during dark/light mode switches.
class BrandThemeColors extends ThemeExtension<BrandThemeColors> {
  final Color primaryBrand;
  final Color badgeBackground;
  final Color cardGlow;

  const BrandThemeColors({
    required this.primaryBrand,
    required this.badgeBackground,
    required this.cardGlow,
  });

  @override
  BrandThemeColors copyWith({
    Color? primaryBrand,
    Color? badgeBackground,
    Color? cardGlow,
  }) {
    return BrandThemeColors(
      primaryBrand: primaryBrand ?? this.primaryBrand,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      cardGlow: cardGlow ?? this.cardGlow,
    );
  }

  @override
  BrandThemeColors lerp(ThemeExtension<BrandThemeColors>? other, double t) {
    if (other is! BrandThemeColors) return this;
    return BrandThemeColors(
      primaryBrand: Color.lerp(primaryBrand, other.primaryBrand, t)!,
      badgeBackground: Color.lerp(badgeBackground, other.badgeBackground, t)!,
      cardGlow: Color.lerp(cardGlow, other.cardGlow, t)!,
    );
  }

  static const light = BrandThemeColors(
    primaryBrand: Color(0xFF6366F1),
    badgeBackground: Color(0xFFEEF2FF),
    cardGlow: Color(0x1A6366F1),
  );

  static const dark = BrandThemeColors(
    primaryBrand: Color(0xFF818CF8),
    badgeBackground: Color(0xFF312E81),
    cardGlow: Color(0x33818CF8),
  );
}

// --- 4. ATOMIC BUTTON COMPONENT ---
enum AppButtonVariant { primary, secondary, danger }

class AppAtomicButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  const AppAtomicButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brand = isDark ? BrandThemeColors.dark : BrandThemeColors.light;

    Color bg;
    Color fg;

    switch (variant) {
      case AppButtonVariant.primary:
        bg = brand.primaryBrand;
        fg = Colors.white;
        break;
      case AppButtonVariant.secondary:
        bg = isDark ? Colors.white12 : Colors.grey.shade200;
        fg = isDark ? Colors.white : Colors.black87;
        break;
      case AppButtonVariant.danger:
        bg = const Color(0xFFEF4444);
        fg = Colors.white;
        break;
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: (onPressed == null || isLoading) ? 0.6 : 1.0,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ] else if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  label,
                  style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Day46LessonView extends StatefulWidget {
  const Day46LessonView({super.key});

  @override
  State<Day46LessonView> createState() => _Day46LessonViewState();
}

class _Day46LessonViewState extends State<Day46LessonView> {
  bool _isDarkMode = false;
  bool _buttonLoading = false;

  void _testButtonLoading() {
    setState(() => _buttonLoading = true);
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _buttonLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeData = _isDarkMode ? ThemeData.dark() : ThemeData.light();
    final brand = _isDarkMode ? BrandThemeColors.dark : BrandThemeColors.light;

    return Theme(
      data: themeData.copyWith(
        extensions: [brand],
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(Icons.palette_outlined, color: Color(0xFF6366F1)),
              SizedBox(width: 12),
              Text('Day 46: Design Systems'),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(_isDarkMode ? Icons.dark_mode : Icons.light_mode),
              onPressed: () => setState(() => _isDarkMode = !_isDarkMode),
              tooltip: 'Toggle Design Theme',
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Section 1: Design Tokens Overview
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Design Tokens & ThemeExtensions',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Tokens standardize UI attributes (colors, spacing, radiuses) across 100+ screens.',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _buildTokenChip('Spacing.xs: 4px'),
                        _buildTokenChip('Spacing.md: 16px'),
                        _buildTokenChip('Radius.md: 16px'),
                        _buildTokenChip('Radius.pill: 999px'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Section 2: Atomic Button Component Showcase
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Atomic Button Showcase',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        AppAtomicButton(
                          label: 'Primary Token',
                          icon: Icons.check,
                          isLoading: _buttonLoading,
                          onPressed: _testButtonLoading,
                        ),
                        AppAtomicButton(
                          label: 'Secondary',
                          variant: AppButtonVariant.secondary,
                          onPressed: () {},
                        ),
                        AppAtomicButton(
                          label: 'Danger',
                          variant: AppButtonVariant.danger,
                          onPressed: () {},
                        ),
                        const AppAtomicButton(
                          label: 'Disabled',
                          onPressed: null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTokenChip(String label) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      backgroundColor: Colors.indigo.withOpacity(0.08),
      side: BorderSide(color: Colors.indigo.withOpacity(0.2)),
    );
  }
}
