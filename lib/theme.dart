import 'package:flutter/material.dart';

enum AppTheme{light,dark}

class ThemeProvider with ChangeNotifier {
  ThemeData _themeData;
  AppTheme _themeType;

  ThemeProvider(this._themeType) : _themeData = _themeType == AppTheme.light ? _lightTheme : _darkTheme;

  ThemeData get themeData => _themeData;
  AppTheme get themeType => _themeType;

  void toggleTheme() {
    if (_themeType == AppTheme.light) {
      _themeData = _darkTheme;
      _themeType = AppTheme.dark;
    } else {
      _themeData = _lightTheme;
      _themeType = AppTheme.light;
    }
    notifyListeners(); // This is crucial! It tells the UI to rebuild.
  }
  void setTheme(AppTheme theme) {
    if (_themeType != theme) { // Only change if the new theme is different
      _themeType = theme;
      _themeData = (theme == AppTheme.light) ? _lightTheme : _darkTheme;
      notifyListeners(); // Notify widgets to rebuild
    }
  }
}


final _lightTheme = ThemeData(
  primarySwatch: Colors.cyan,
  brightness: Brightness.light,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.black87,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontFamily: 'Caveat',
      fontSize: 24, // Explicitly set font size
    ),
    iconTheme: IconThemeData(color: Colors.white), // Drawer icon color
  ),
  scaffoldBackgroundColor: Colors.white, // A light grey for the background
  cardColor: Colors.white,
  iconTheme: const IconThemeData(color: Colors.black87),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.black, fontFamily: 'Merriweather'),
    bodyMedium: TextStyle(color: Colors.black87, fontFamily: 'Merriweather'),
    titleLarge: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontFamily: 'Merriweather'),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      side: const BorderSide(color: Color.fromRGBO(0, 250, 229, 1),width: 3),
      backgroundColor: Colors.white,
      foregroundColor: Color.fromRGBO(0, 250, 229, 1), // Icon/text color
      shadowColor: const Color.fromRGBO(0, 250, 229, 1),
    ),
  ),
  listTileTheme: ListTileThemeData(
    tileColor: Colors.white,
    textColor: Colors.black,
    shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color.fromRGBO(0, 250, 229, 1), width: 3),
        borderRadius: BorderRadius.circular(12.0)
    ),
  ),

);

final _darkTheme = ThemeData(
  primarySwatch: Colors.cyan,
  brightness: Brightness.dark,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    titleTextStyle: TextStyle(
      color: Colors.black87,
      fontWeight: FontWeight.bold,
      fontFamily: 'Caveat',
      fontSize: 24,
    ),
    iconTheme: IconThemeData(color: Colors.black87), // Drawer icon color
  ),
  scaffoldBackgroundColor: Colors.black,
  cardColor: const Color(0xAB9C9999), // A dark grey for cards
  iconTheme: const IconThemeData(color: Colors.white),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white,fontFamily: 'Merriweather'),
    bodyMedium: TextStyle(color: Colors.white,fontFamily: 'Merriweather'),
    titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold,fontFamily: 'Merriweather'),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      side: const BorderSide(color: Color.fromRGBO(0, 250, 229, 1)),
      backgroundColor: const Color(0xFF000000),
      foregroundColor: Color.fromRGBO(0, 250, 229, 1), // Icon/text color
      shadowColor: const Color.fromRGBO(0, 250, 229, 1),
    ),
  ),
  listTileTheme: ListTileThemeData(
    tileColor: Colors.black,
    textColor: Colors.white,
    shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color.fromRGBO(0, 250, 229, 1), width: 1),
        borderRadius: BorderRadius.circular(12.0)
    ),
  )
);