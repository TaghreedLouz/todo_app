import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/task.dart';
import '../services/notification_service.dart';
import '../services/task_repository.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
    required this.repository,
    required this.notifications,
  });
  final TaskRepository repository;
  final NotificationService notifications;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  int _filter = 0;

  Future<void> _openForm([Task? task]) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TaskFormScreen(
          repository: widget.repository,
          notifications: widget.notifications,
          task: task,
        ),
      ),
    );
  }

  Future<void> _toggle(Task task, bool isDone) async {
    await widget.repository.update(task.copyWith(isDone: isDone));
    if (isDone) {
      await widget.notifications.cancel(task.id);
    } else if (task.reminderAt != null) {
      await widget.notifications.schedule(task.copyWith(isDone: false));
    }
  }

  Future<void> _delete(Task task) async {
    await widget.repository.delete(task.id);
    await widget.notifications.cancel(task.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم حذف المهمة'),
        action: SnackBarAction(
          label: 'تراجع',
          onPressed: () async {
            await widget.repository.save(task);
            if (!task.isDone && task.reminderAt != null) {
              await widget.notifications.schedule(task);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('مهامي', style: TextStyle(fontWeight: FontWeight.bold)),
      actions: [
        IconButton(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          tooltip: 'مهمة جديدة',
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openForm(),
      icon: const Icon(Icons.add),
      label: const Text('مهمة جديدة'),
    ),
    body: ValueListenableBuilder<Box<Task>>(
      valueListenable: widget.repository.listenable,
      builder: (context, box, _) {
        final all = widget.repository.all;
        final tasks =
            all
                .where(
                  (task) =>
                      _filter == 0 ||
                      (_filter == 1 ? !task.isDone : task.isDone),
                )
                .toList()
              ..sort(
                (a, b) => (a.reminderAt ?? DateTime(9999)).compareTo(
                  b.reminderAt ?? DateTime(9999),
                ),
              );
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'كل ما تحتاج إنجازه، في مكان واحد.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Wrap(
                spacing: 8,
                children: [(0, 'الكل'), (1, 'قيد الإنجاز'), (2, 'مكتملة')]
                    .map(
                      (item) => ChoiceChip(
                        label: Text(item.$2),
                        selected: _filter == item.$1,
                        onSelected: (_) => setState(() => _filter = item.$1),
                      ),
                    )
                    .toList(),
              ),
            ),
            Expanded(
              child: tasks.isEmpty
                  ? _EmptyState(filtered: all.isNotEmpty)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        return _TaskCard(
                          task: task,
                          onToggle: (value) => _toggle(task, value),
                          onEdit: () => _openForm(task),
                          onDelete: () => _delete(task),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filtered});
  final bool filtered;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: const Color(0xffe4eee9),
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Icon(Icons.task_alt, size: 42, color: Color(0xff39746b)),
        ),
        const SizedBox(height: 18),
        Text(
          filtered ? 'لا توجد مهام هنا' : 'ابدأ بخطوة صغيرة',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          filtered ? 'جرّب اختيار تصنيف آخر.' : 'أضف مهمتك الأولى ورتّب يومك.',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ],
    ),
  );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });
  final Task task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = task.reminderAt;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: task.isDone,
              onChanged: (value) => onToggle(value ?? false),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: task.isDone
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.isDone ? Colors.grey : null,
                    ),
                  ),
                  if (task.description.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ),
                  if (date != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: 16,
                            color: Colors.teal.shade700,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('تعديل')),
                PopupMenuItem(value: 'delete', child: Text('حذف')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
