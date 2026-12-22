import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/notification_service.dart';
import '../services/task_repository.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({
    super.key,
    required this.repository,
    required this.notifications,
    this.task,
  });
  final TaskRepository repository;
  final NotificationService notifications;
  final Task? task;
  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title ?? '');
  late final _description = TextEditingController(
    text: widget.task?.description ?? '',
  );
  DateTime? _reminder;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    _reminder = widget.task?.reminderAt;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _reminder ?? now.add(const Duration(hours: 1));
    final day = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(DateTime(now.year, now.month, now.day))
          ? now
          : initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time != null) {
      setState(
        () => _reminder = DateTime(
          day.year,
          day.month,
          day.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_reminder != null && _reminder!.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('اختر موعداً في المستقبل.')));
      return;
    }
    setState(() => _saving = true);
    final old = widget.task;
    final task = Task(
      id: old?.id ?? widget.repository.nextId(),
      title: _title.text.trim(),
      description: _description.text.trim(),
      reminderAt: _reminder,
      isDone: old?.isDone ?? false,
    );
    try {
      await widget.repository.save(task);
      if (old != null) await widget.notifications.cancel(old.id);
      if (!task.isDone && task.reminderAt != null) {
        await widget.notifications.schedule(task);
      }
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حفظ المهمة. حاول مجدداً.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.task == null ? 'مهمة جديدة' : 'تعديل المهمة'),
    ),
    body: SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              'خطط ليومك',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'أضف التفاصيل وحدد وقت التذكير الذي يناسبك.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _title,
              autofocus: widget.task == null,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'عنوان المهمة',
                hintText: 'مثال: مراجعة الملاحظات',
                prefixIcon: Icon(Icons.edit_note),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'أدخل عنوان المهمة.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'الوصف (اختياري)',
                hintText: 'أضف أي تفاصيل تساعدك…',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'التذكير',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: const Icon(Icons.calendar_month_outlined),
              ),
              label: Text(
                _reminder == null
                    ? 'اختر التاريخ والوقت'
                    : '${_reminder!.year}/${_reminder!.month.toString().padLeft(2, '0')}/${_reminder!.day.toString().padLeft(2, '0')}  ${_reminder!.hour.toString().padLeft(2, '0')}:${_reminder!.minute.toString().padLeft(2, '0')}',
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                alignment: AlignmentDirectional.centerStart,
              ),
            ),
            if (_reminder != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _reminder = null),
                  icon: const Icon(Icons.close, size: 17),
                  label: const Text('إزالة التذكير'),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(widget.task == null ? 'حفظ المهمة' : 'حفظ التعديلات'),
            ),
            TextButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
          ],
        ),
      ),
    ),
  );
}
