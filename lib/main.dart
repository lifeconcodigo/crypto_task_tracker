import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/di/injection.dart';
import 'presentation/screens/home_screen.dart'; // Importa la nueva pantalla
import 'theme/app_theme.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  // Asegura la correcta vinculación de servicios con el framework
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializamos GetIt y registramos la base de datos de Drift
  setupLocator();

  // Cargamos el archivo .env
  await dotenv.load(fileName: ".env");

  runApp(
    // ProviderScope es obligatorio para que todos los Providers de Riverpod funcionen
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto & Task Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}

