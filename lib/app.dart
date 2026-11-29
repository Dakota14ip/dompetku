import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/category_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/widget_settings_provider.dart';
import 'ui/screens/home_screen.dart';

class DompetkuApp extends StatelessWidget {
  const DompetkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoryProvider()..loadCategories(),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider()..loadAll(),
        ),
        ChangeNotifierProvider(
          create: (_) => WidgetSettingsProvider()..loadSettings(),
        ),
      ],
      child: MaterialApp(
        title: 'Dompetku',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        darkTheme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
