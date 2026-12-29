import 'package:flutter/material.dart';
import '../models/assistant_model.dart';

class AssistantThemePalette {
  final Color primary;
  final Color accent;
  final Color background;
  final Color surface;

  const AssistantThemePalette({
    required this.primary,
    required this.accent,
    required this.background,
    required this.surface,
  });
}

class AssistantThemes {
  static AssistantThemePalette forAssistant(AssistantId id) {
    switch (id) {
      case AssistantId.jarvis:
        return const AssistantThemePalette(
          primary: Color(0xFF1E88E5),
          accent: Color(0xFFFFB300),
          background: Color(0xFF060D1A),
          surface: Color(0xFF0E1B30),
        );
      case AssistantId.spidey:
        return const AssistantThemePalette(
          primary: Color(0xFFE53935),
          accent: Color(0xFF29B6F6),
          background: Color(0xFF14070B),
          surface: Color(0xFF240D14),
        );
      case AssistantId.ultron:
        return const AssistantThemePalette(
          primary: Color(0xFFD32F2F),
          accent: Color(0xFFFF5252),
          background: Color(0xFF08080A),
          surface: Color(0xFF161316),
        );
      case AssistantId.nova:
        return const AssistantThemePalette(
          primary: Color(0xFF8E24AA),
          accent: Color(0xFF00E5FF),
          background: Color(0xFF0A0618),
          surface: Color(0xFF16102E),
        );
    }
  }

  static ThemeData buildTheme(AssistantId id) {
    final palette = forAssistant(id);
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.dark(
        primary: palette.primary,
        secondary: palette.accent,
        surface: palette.surface,
      ),
      useMaterial3: true,
    );
  }
}
