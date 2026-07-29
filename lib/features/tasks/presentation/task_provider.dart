import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart'; // Requerido para envolver valores con la clase 'Value'
import '../data/task_database.dart';
import '../data/task_repository.dart';

// 1. El proveedor del repositorio se mantiene igual
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});

// 2. CORRECCIÓN: Ahora usamos NotifierProvider en lugar de StateNotifierProvider
final taskListProvider = NotifierProvider<TaskListNotifier, List<Task>>(() {
  return TaskListNotifier();
});


// 3. CORRECCIÓN: Cambiamos 'extends StateNotifier' por 'extends Notifier'
class TaskListNotifier extends Notifier<List<Task>> {
  
  // En la arquitectura moderna de Riverpod, no usamos constructor.
  // Inicializamos el estado dentro del método build().
  @override
  List<Task> build() {
    // ref está disponible de forma global dentro de la clase Notifier
    final repository = ref.watch(taskRepositoryProvider);
    
    // Disparamos la carga inicial de datos de forma asíncrona
    _loadTasks(repository);
    
    // Retornamos el estado inicial (una lista vacía) mientras cargan los datos
    return [];
  }

  // Método interno para cargar las tareas usando el repositorio
  Future<void> _loadTasks(TaskRepository repository) async {
    final tasks = await repository.getAllTasks();
    state = tasks; // 'state' vuelve a funcionar perfectamente aquí
  }

  // Método público por si necesitas forzar un refresco manual de la UI
  Future<void> refreshTasks() async {
    final repository = ref.read(taskRepositoryProvider);
    await _loadTasks(repository);
  }

  Future<void> addTask(String title, String description) async {
    final repository = ref.read(taskRepositoryProvider);
    
    final newTask = TasksCompanion(
      title: Value(title),
      description: Value(description),
      createdAt: Value(DateTime.now()),
    );

    await repository.insertTask(newTask);
    await refreshTasks(); // Actualizamos el estado local
  }

  Future<void> toggleTaskStatus(Task task) async {
    final repository = ref.read(taskRepositoryProvider);
    
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    await repository.updateTask(updatedTask);
    await refreshTasks();
  }

  Future<void> deleteTask(int id) async {
    final repository = ref.read(taskRepositoryProvider);
    
    await repository.deleteTask(id);
    await refreshTasks();
  }
}