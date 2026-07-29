import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/tasks/presentation/task_provider.dart';
import '../../theme/app_theme.dart';

class TasksTab extends ConsumerWidget {
  const TasksTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskListProvider);
    final pendingCount = tasks.where((t) => !t.isCompleted).length;
    final doneCount = tasks.where((t) => t.isCompleted).length;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: CustomScrollView(
        slivers: [
          // Encabezado de sección (mismo estilo que Crypto)
          SliverToBoxAdapter(
            child: _TasksHeader(
              pending: pendingCount,
              done: doneCount,
            ),
          ),

          if (tasks.isEmpty)
            const SliverFillRemaining(child: _EmptyTaskView())
          else ...[
            // Sub-sección: Pendientes
            if (pendingCount > 0) ...[
              _SectionLabel(
                label: 'Pendientes',
                count: pendingCount,
                color: AppTheme.navy,
              ),
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final pending =
                          tasks.where((t) => !t.isCompleted).toList();
                      return _TaskCard(
                        task: pending[index],
                        ref: ref,
                      );
                    },
                    childCount: pendingCount,
                  ),
                ),
              ),
            ],

            // Sub-sección: Completadas
            if (doneCount > 0) ...[
              _SectionLabel(
                label: 'Completadas',
                count: doneCount,
                color: AppTheme.success,
              ),
              SliverPadding(
                padding: const EdgeInsets.only(
                    left: 16, right: 16, top: 2, bottom: 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final done =
                          tasks.where((t) => t.isCompleted).toList();
                      return _TaskCard(
                        task: done[index],
                        ref: ref,
                        dimmed: true,
                      );
                    },
                    childCount: doneCount,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
      floatingActionButton: _AddTaskButton(ref: ref),
    );
  }
}

// ─────────────────────────────────────────
// Encabezado con contadores estilo dashboard
// ─────────────────────────────────────────
class _TasksHeader extends StatelessWidget {
  final int pending;
  final int done;

  const _TasksHeader({required this.pending, required this.done});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      decoration: const BoxDecoration(
        color: AppTheme.navy,
        border: Border(bottom: BorderSide(color: AppTheme.gold, width: 2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mis Tareas',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 32,
                    height: 2.5,
                    decoration: const BoxDecoration(
                      color: AppTheme.gold,
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              // Contadores mini (stat chips del dashboard)
              Row(
                children: [
                  _StatChip(
                    value: pending.toString(),
                    label: 'Pendientes',
                    color: AppTheme.gold,
                  ),
                  const SizedBox(width: 8),
                  _StatChip(
                    value: done.toString(),
                    label: 'Listas',
                    color: const Color(0xFF4ECB2A),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            pending == 0
                ? '¡Todo al día! Sin tareas pendientes.'
                : '$pending tarea${pending > 1 ? 's' : ''} por completar',
            style: TextStyle(
              color: Colors.white.withValues(alpha: .5),
              fontSize: 12,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatChip(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: .4), width: 1),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: .8),
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// Label de sub-sección (Pendientes / Completadas)
// ─────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _SectionLabel(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// Tarjeta de tarea (estilo card del dashboard)
// ─────────────────────────────────────────
class _TaskCard extends StatelessWidget {
  final dynamic task;
  final WidgetRef ref;
  final bool dimmed;

  const _TaskCard({
    required this.task,
    required this.ref,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppTheme.danger.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.danger.withValues(alpha: .3)),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: AppTheme.danger, size: 22),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Eliminar tarea'),
            content: Text(
                '¿Eliminar "${task.title}"? Esta acción no se puede deshacer.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.danger,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        ref.read(taskListProvider.notifier).deleteTask(task.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tarea "${task.title}" eliminada'),
            backgroundColor: AppTheme.navy,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(16),
          ),
        );
      },
      child: Opacity(
        opacity: dimmed ? 0.55 : 1.0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              left: BorderSide(
                color: task.isCompleted ? AppTheme.success : AppTheme.gold,
                width: 3,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.navy.withValues(alpha: .05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: GestureDetector(
              onTap: () =>
                  ref.read(taskListProvider.notifier).toggleTaskStatus(task),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: task.isCompleted
                      ? AppTheme.success
                      : Colors.transparent,
                  border: Border.all(
                    color: task.isCompleted
                        ? AppTheme.success
                        : AppTheme.textMuted.withValues(alpha: .5),
                    width: 1.5,
                  ),
                ),
                child: task.isCompleted
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 16)
                    : null,
              ),
            ),
            title: Text(
              task.title,
              style: TextStyle(
                color: AppTheme.navy,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                decoration:
                    task.isCompleted ? TextDecoration.lineThrough : null,
                decorationColor: AppTheme.textMuted,
              ),
            ),
            subtitle: task.description != null && task.description!.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      task.description!,
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : null,
            trailing: const Icon(Icons.drag_indicator_rounded,
                color: Color(0xFFDDDDDD), size: 18),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// Estado vacío
// ─────────────────────────────────────────
class _EmptyTaskView extends StatelessWidget {
  const _EmptyTaskView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.navy.withValues(alpha: .06),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_outline_rounded,
                color: AppTheme.gold, size: 32),
          ),
          const SizedBox(height: 14),
          const Text(
            '¡Todo al día!',
            style: TextStyle(
              color: AppTheme.navy,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'No tienes tareas pendientes.',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// FAB para agregar tareas con dialog elegante
// ─────────────────────────────────────────
class _AddTaskButton extends StatelessWidget {
  final WidgetRef ref;
  const _AddTaskButton({required this.ref});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _showAddTaskDialog(context, ref),
      tooltip: 'Nueva tarea',
      child: const Icon(Icons.add_rounded, size: 26),
    );
  }

  void _showAddTaskDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: AppTheme.navy.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Título del panel
              const Text(
                'Nueva Tarea',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              // Barra dorada decorativa
              Container(
                width: 28,
                height: 2.5,
                margin: const EdgeInsets.only(top: 6, bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              TextField(
                controller: titleController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  prefixIcon: Icon(Icons.title_rounded,
                      color: AppTheme.textMuted, size: 18),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  prefixIcon: Icon(Icons.notes_rounded,
                      color: AppTheme.textMuted, size: 18),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.textMuted,
                        side: BorderSide(
                            color: AppTheme.navy.withValues(alpha: .15)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        if (titleController.text.trim().isNotEmpty) {
                          ref.read(taskListProvider.notifier).addTask(
                                titleController.text.trim(),
                                descController.text.trim(),
                              );
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      child: const Text('Guardar tarea'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
