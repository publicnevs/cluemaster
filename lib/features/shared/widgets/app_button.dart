// lib/features/shared/widgets/app_button.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_provider.dart';

enum AppButtonVariant { primary, secondary, tertiary, danger }
enum AppButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final String? tooltip;

  const AppButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final buttonStyle = AppButtons.style(themeProvider.theme, variant, size);

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: buttonStyle,
      child: isLoading ? const CircularProgressIndicator() : child,
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }

    return button;
  }
}

class AppButtons {
  static ButtonStyle style(AppTheme theme, AppButtonVariant variant, AppButtonSize size) {
    final double radius = switch (size) {
      AppButtonSize.small => 8.0,
      AppButtonSize.medium => 12.0,
      AppButtonSize.large => 16.0,
    };

    final EdgeInsets padding = switch (size) {
      AppButtonSize.small => const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      AppButtonSize.medium => const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      AppButtonSize.large => const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    };

    final Color backgroundColor = switch (variant) {
      AppButtonVariant.primary => theme.primary,
      AppButtonVariant.secondary => theme.surface,
      AppButtonVariant.tertiary => Colors.transparent,
      AppButtonVariant.danger => theme.danger,
    };

    final Color foregroundColor = switch (variant) {
      AppButtonVariant.primary => theme.onPrimary,
      AppButtonVariant.secondary => theme.onSurface,
      AppButtonVariant.tertiary => theme.primary,
      AppButtonVariant.danger => Colors.white,
    };

    final BorderSide borderSide = switch (variant) {
      AppButtonVariant.secondary => BorderSide(color: theme.accent, width: 1.5),
      _ => BorderSide.none,
    };

    return ButtonStyle(
      padding: MaterialStateProperty.all(padding),
      shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))),
      backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.disabled)) {
          return backgroundColor.withOpacity(0.5);
        }
        if (states.contains(MaterialState.pressed)) {
          return HSLColor.fromColor(backgroundColor).withLightness((HSLColor.fromColor(backgroundColor).lightness - 0.1).clamp(0.0, 1.0)).toColor();
        }
        if (states.contains(MaterialState.hovered)) {
          return HSLColor.fromColor(backgroundColor).withLightness((HSLColor.fromColor(backgroundColor).lightness + 0.1).clamp(0.0, 1.0)).toColor();
        }
        return backgroundColor;
      }),
      foregroundColor: MaterialStateProperty.resolveWith<Color>((states) {
        if (states.contains(MaterialState.disabled)) {
          return foregroundColor.withOpacity(0.5);
        }
        return foregroundColor;
      }),
      side: MaterialStateProperty.all(borderSide),
      overlayColor: MaterialStateProperty.all(Colors.white10),
      animationDuration: const Duration(milliseconds: 120),
    );
  }
}
