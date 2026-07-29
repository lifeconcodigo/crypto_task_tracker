import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// El archivo generado que creará build_runner
part 'task_database.g.dart';

// 1. Definimos la estructura de la tabla SQL en la base de datos
class Tasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 50)();
  TextColumn get description => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

// 2. Vinculamos la tabla a la base de datos de Drift
@DriftDatabase(tables: [Tasks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // driftDatabase se encarga de elegir la mejor ruta de almacenamiento en el dispositivo
  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'crypto_tracker_database');
  }
}