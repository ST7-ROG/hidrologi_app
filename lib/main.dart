import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'logic/theme_manager.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';

final themeManager = ThemeManager();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // ✅ Fix 1: method terpisah agar removeListener bisa hapus referensi yang sama
  void _onThemeChanged() => setState(() {});

  @override
  void initState() {
    super.initState();
    themeManager.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    themeManager.removeListener(_onThemeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kalkulator Hidrologi',
      themeMode: themeManager.mode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: const MainNavigation(),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    // ✅ Fix 2: hapus variable 'seed' yang tidak terpakai, langsung inline
    final cs = ColorScheme.fromSeed(
      seedColor: const Color(0xFF1565C0),
      brightness: brightness,
    ).copyWith(
      primary: isDark
          ? const Color(0xFF90CAF9)
          : const Color(0xFF1565C0),
      primaryContainer: isDark
          ? const Color(0xFF0D2137)
          : const Color(0xFFDCEEFD),
      secondary: isDark
          ? const Color(0xFF80DEEA)
          : const Color(0xFF00838F),
      surface: isDark
          ? const Color(0xFF111827)
          : const Color(0xFFFAFAFA),
      surfaceContainerLowest: isDark
          ? const Color(0xFF0A0F1A)
          : const Color(0xFFF0F4F8),
      surfaceContainerHighest: isDark
          ? const Color(0xFF1E2736)
          : const Color(0xFFE8EDF5),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      // ✅ Fix 3: hapus fontFamily 'sans-serif' — bukan font valid di Flutter
      cardTheme: CardThemeData(       // ✅ Fix 4: CardTheme → CardThemeData
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        color: isDark ? const Color(0xFF1A2233) : Colors.white,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: isDark
            ? const Color(0xFF0D1B2E)
            : const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        // systemOverlayStyle sama untuk keduanya, pakai const langsung
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:
            isDark ? const Color(0xFF111827) : Colors.white,
        indicatorColor: isDark
            ? const Color(0xFF90CAF9).withAlpha(51)   // ✅ Fix 5: withOpacity → withAlpha
            : const Color(0xFF1565C0).withAlpha(31),  // 0.12 * 255 ≈ 31
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? const Color(0xFF1E2736)
            : const Color(0xFFF0F4F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF2A3A50)
                : const Color(0xFFDDE3EC),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF90CAF9)
                : const Color(0xFF1565C0),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFFE53935), width: 2),
        ),
      ),
    );
  }
}

// ── Main Navigation ───────────────────────────────────────────────────────────
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;

  // ✅ Fix 1 (sama): NavigationState juga perlu rebuild saat tema berubah
  void _onThemeChanged() => setState(() {});

  @override
  void initState() {
    super.initState();
    themeManager.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    themeManager.removeListener(_onThemeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // ✅ Fix: hapus 'isDark' yang deklarasi tapi tidak dipakai di sini

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [HomeScreen(), HistoryScreen()],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: scheme.outlineVariant.withAlpha(77), // ✅ withOpacity → withAlpha
              width: 0.5,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined,
                  color: scheme.onSurfaceVariant),
              selectedIcon:
                  Icon(Icons.calculate, color: scheme.primary),
              label: 'Kalkulator',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined,
                  color: scheme.onSurfaceVariant),
              selectedIcon:
                  Icon(Icons.history, color: scheme.primary),
              label: 'Riwayat',
            ),
          ],
        ),
      ),
    );
  }
}