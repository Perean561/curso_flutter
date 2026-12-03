import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/restaurant_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authProvider = AuthProvider();
  final themeProvider = ThemeProvider();
  await Future.wait([
    authProvider.loadSession(),
    themeProvider.loadTheme(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => RestaurantProvider()),
      ],
      child: const RestaurantApp(),
    ),
  );
}

class RestaurantApp extends StatelessWidget {
  const RestaurantApp({super.key});

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    // Material Design Dark Theme: superficie base #121212 con elevaciones BlueGrey desaturadas
    final colorScheme = isDark
        ? const ColorScheme.dark(
            primary: Color(0xFF90A4AE), // BlueGrey 300 desaturado
            onPrimary: Color(0xFF102027),
            primaryContainer: Color(0xFF263238), // BlueGrey 900
            onPrimaryContainer: Color(0xFFCFD8DC),
            secondary: Color(0xFFB0BEC5), // BlueGrey 200
            onSecondary: Color(0xFF1C262B),
            surface: Color(0xFF121212),
            onSurface: Color(0xFFE2E8F0), // 87% énfasis
            onSurfaceVariant: Color(0xFF94A3B8), // 60% énfasis
            outline: Color(0xFF334155),
            error: Color(0xFFCF6679), // Error estándar Material Dark
            onError: Color(0xFF121212),
          )
        : const ColorScheme.light(
            primary: Color(0xFF37474F), // BlueGrey 800
            onPrimary: Colors.white,
            primaryContainer: Color(0xFFCFD8DC), // BlueGrey 100
            onPrimaryContainer: Color(0xFF102027),
            secondary: Color(0xFF546E7A), // BlueGrey 600
            onSecondary: Colors.white,
            surface: Color(0xFFF4F6F8),
            onSurface: Color(0xFF1E293B),
            onSurfaceVariant: Color(0xFF475569),
            outline: Color(0xFFCBD5E1),
            error: Color(0xFFB00020),
            onError: Colors.white,
          );

    // Superficies elevadas según escala Material Dark Theme (1dp, 4dp, 8dp)
    final cardSurface = isDark ? const Color(0xFF1D2024) : Colors.white;
    final barSurface =
        isDark ? const Color(0xFF23272C) : const Color(0xFF263238);
    final inputSurface =
        isDark ? const Color(0xFF25292E) : const Color(0xFFECEFF1);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: barSurface,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: isDark ? 0 : 1,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        color: cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : const Color(0xFFDCE2E8),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? const Color(0xFF22262B) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? const Color(0xFF22262B) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputSurface,
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : const Color(0xFFCBD5E1),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor:
            isDark ? const Color(0xFF455A64) : const Color(0xFF37474F),
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:
            isDark ? const Color(0xFF1C1F23) : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? const Color(0xFF37474F)
            : const Color(0xFFCFD8DC),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: isDark ? Colors.white : const Color(0xFF102027),
            );
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = context.watch<AuthProvider>().isAuthenticated;
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      title: 'BistroPOS',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: isAuth ? const HomeScreen() : const LoginScreen(),
    );
  }
}