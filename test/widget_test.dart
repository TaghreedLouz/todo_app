import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/models/task.dart';

void main() {
  test('task copies preserve values and allow completion updates', () {
    final task = Task(
      id: 1,
      title: 'مراجعة الدرس',
      description: 'الفصل الأول',
      reminderAt: DateTime(2026, 12, 22, 9),
    );

    final completed = task.copyWith(isDone: true);

    expect(completed.id, 1);
    expect(completed.title, 'مراجعة الدرس');
    expect(completed.description, 'الفصل الأول');
    expect(completed.reminderAt, DateTime(2026, 12, 22, 9));
    expect(completed.isDone, isTrue);
  });
}
