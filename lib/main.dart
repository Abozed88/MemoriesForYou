import 'package:flutter/material.dart';
import 'login.dart';
import 'home.dart';
import 'theme.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => ThemeProvider(AppTheme.dark),
      child: const MyApp()
    )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider> (
      builder: (context, themeProvider, child) {
       return MaterialApp(
         home: Login(),
         debugShowCheckedModeBanner: false,
         theme: themeProvider.themeData,
       );
      }
    );
  }
}
