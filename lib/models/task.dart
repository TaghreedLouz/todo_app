import 'package:hive/hive.dart';

class Task {
  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.reminderAt,
    this.isDone = false,
  });
  final int id;
  final String title;
  final String description;
  final DateTime? reminderAt;
  final bool isDone;
  Task copyWith({
    String? title,
    String? description,
    DateTime? reminderAt,
    bool clearReminder = false,
    bool? isDone,
  }) => Task(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    reminderAt: clearReminder ? null : reminderAt ?? this.reminderAt,
    isDone: isDone ?? this.isDone,
  );
}

class TaskAdapter extends TypeAdapter<Task> {
  @override
  int get typeId => 0;
  @override
  Task read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (var i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: f[0] as int,
      title: f[1] as String,
      description: f[2] as String,
      reminderAt: f[3] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(f[3] as int),
      isDone: f[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.reminderAt?.millisecondsSinceEpoch)
      ..writeByte(4)
      ..write(obj.isDone);
  }
}
