import 'package:get_it/get_it.dart';
import '../../../features/tasks/data/task_database.dart';

final getIt = GetIt.instance;

void setupLocator() {
  // Inicializamos la instancia única de la base de datos Drift
  final database = AppDatabase();
  
  // La registramos en GetIt como un Singleton
  getIt.registerSingleton<AppDatabase>(database);
}