
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// --- Theme Provider ---
class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setSystemTheme() {
    _themeMode = ThemeMode.system;
    notifyListeners();
  }
}

// --- App Theme ---

// 1. Color Palette (Vibrant and Energetic)
const Color _primarySeedColor = Color(0xFFE91E63); // A bold pink for energy
const Color _secondaryColor = Color(0xFFFFC107); // Amber for a playful contrast

// 2. Typography (Expressive and Hierarchical)
final TextTheme _appTextTheme = TextTheme(
  displayLarge: GoogleFonts.russoOne(
      fontSize: 57, fontWeight: FontWeight.bold, letterSpacing: -1.5),
  headlineMedium: GoogleFonts.oswald(
      fontSize: 34, fontWeight: FontWeight.w500, letterSpacing: 0.25),
  titleLarge: GoogleFonts.montserrat(
      fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 0.15),
  bodyLarge: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.normal),
  bodyMedium: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.normal),
  labelLarge: GoogleFonts.montserrat(
      fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1.25),
);

// 3. Main Background Decoration (with Texture)
final BoxDecoration appBackgroundDecoration = BoxDecoration(
  image: DecorationImage(
    image: const AssetImage('assets/images/noise_texture.png'),
    fit: BoxFit.cover,
    opacity: 0.03, // Subtle texture
  ),
);

// 4. Light Theme
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorScheme: ColorScheme.fromSeed(
    seedColor: _primarySeedColor,
    secondary: _secondaryColor,
    brightness: Brightness.light,
  ),
  textTheme: _appTextTheme,
  appBarTheme: AppBarTheme(
    backgroundColor: _primarySeedColor,
    foregroundColor: Colors.white,
    titleTextStyle: _appTextTheme.titleLarge?.copyWith(color: Colors.white),
    elevation: 4,
    shadowColor: Colors.black.withOpacity(0.3),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: _primarySeedColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      textStyle: _appTextTheme.labelLarge,
      elevation: 5, // "Glow" effect
      shadowColor: _primarySeedColor.withOpacity(0.5),
    ),
  ),
  cardTheme: CardTheme(
    elevation: 8, // "Lifted" look
    shadowColor: Colors.black.withOpacity(0.2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    clipBehavior: Clip.antiAlias,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.grey.shade100.withOpacity(0.8),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _primarySeedColor, width: 2),
    ),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: _primarySeedColor,
    unselectedItemColor: Colors.grey.shade500,
    selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
    type: BottomNavigationBarType.fixed,
    elevation: 10,
  ),
);

// 5. Dark Theme
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: _primarySeedColor,
    secondary: _secondaryColor,
    brightness: Brightness.dark,
  ),
  textTheme: _appTextTheme,
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.grey[900],
    foregroundColor: Colors.white,
    titleTextStyle: _appTextTheme.titleLarge?.copyWith(color: Colors.white),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: Colors.black,
      backgroundColor: _secondaryColor, // Use secondary for dark theme buttons
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
      textStyle: _appTextTheme.labelLarge,
      elevation: 5,
      shadowColor: _secondaryColor.withOpacity(0.5),
    ),
  ),
  cardTheme: CardTheme(
    elevation: 10,
    shadowColor: Colors.black.withOpacity(0.5),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    clipBehavior: Clip.antiAlias,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.grey.shade800.withOpacity(0.8),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _secondaryColor, width: 2),
    ),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Colors.grey[900],
    selectedItemColor: _secondaryColor,
    unselectedItemColor: Colors.grey.shade400,
    selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
    type: BottomNavigationBarType.fixed,
    elevation: 10,
  ),
);
