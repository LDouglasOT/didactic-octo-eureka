import 'package:material_ui/material_ui.dart';

import 'package:exnes/pages/trading_shell.dart';
import 'package:exnes/utils/app_colors.dart';

class ExnesApp extends StatefulWidget {
  const ExnesApp({super.key});

  @override
  State<ExnesApp> createState() => _ExnesAppState();
}

class _ExnesAppState extends State<ExnesApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _setDarkMode(bool isDark) {
    setState(() => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exnes',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: TradingShell(
        isDarkMode: _themeMode == ThemeMode.dark,
        onThemeChanged: _setDarkMode,
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: appAccent,
      brightness: brightness,
    );
    final surface = isDark ? cardSurface : Colors.white;
    final foreground = isDark ? primaryText : const Color(0xFF202020);
    final muted = isDark ? secondaryText : const Color(0xFF666666);
    final border = isDark ? appDivider : const Color(0xFFE1E1E1);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: base.copyWith(
        primary: appAccent,
        onPrimary: appBackground,
        secondary: appAccent,
        onSecondary: appBackground,
        surface: surface,
        onSurface: foreground,
        onSurfaceVariant: muted,
        outline: border,
        outlineVariant: border,
        error: lossColor,
        onError: primaryText,
      ),
      scaffoldBackgroundColor: isDark ? appBackground : const Color(0xFFF4F4F4),
      dividerColor: border,
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? appBackground : const Color(0xFFF4F4F4),
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? navigationSurface : Colors.white,
        indicatorColor: isDark
            ? appAccent.withValues(alpha: 0.16)
            : appAccent.withValues(alpha: 0.18),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? appAccent : muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected) ? appAccent : muted,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: appAccent,
          foregroundColor: appBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: appAccent),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? appAccent : muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? appAccent.withValues(alpha: 0.25)
              : border,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface,
        contentTextStyle: TextStyle(color: foreground),
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? navigationSurface : const Color(0xFFF0F0F0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: appAccent, width: 1.4),
        ),
      ),
    );
  }
}
