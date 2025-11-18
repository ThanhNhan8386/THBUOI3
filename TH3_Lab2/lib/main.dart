import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/api_service.dart';
import 'services/settings_database.dart';
import 'state/reader_state.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final db = SettingsDatabase.instance;

    return ChangeNotifierProvider(
      create: (_) => ReaderState(apiService: apiService, db: db),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sách điện tử',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        home: const HomeScreen(),
      ),
    );
  }
}
