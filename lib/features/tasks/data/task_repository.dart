import 'task_database.dart';
import '../../../core/di/injection.dart';
import 'package:drift/drift.dart';

class TaskRepository {
  // Recuperamos la instancia de la base de datos desde GetIt
  final AppDatabase _db = getIt<AppDatabase>();

  // C: CREATE (Insertar una nueva tarea usando el objeto Companion generado por Drift)
  Future<int> insertTask(TasksCompanion task) async {
    return await _db.into(_db.tasks).insert(task);
  }

  // R: READ (Obtener todas las tareas ordenadas por fecha descendente)
  Future<List<Task>> getAllTasks() async {
    return await (_db.select(_db.tasks)
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)
          ]))
        .get();
  }

  // U: UPDATE (Actualizar una fila completa de la tabla)
  Future<bool> updateTask(Task task) async {
    return await _db.update(_db.tasks).replace(task);
  }

  // D: DELETE (Eliminar una tarea mediante su ID único)
  Future<int> deleteTask(int id) async {
    return await (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
  }
}