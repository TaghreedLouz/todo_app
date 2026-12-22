import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';

import '../models/task.dart';

class TaskRepository {
  TaskRepository(this._box);
  final Box<Task> _box;
  ValueListenable<Box<Task>> get listenable => _box.listenable();
  List<Task> get all => _box.values.toList();
  Future<void> save(Task task) => _box.put(task.id, task);
  Future<void> update(Task task) => save(task);
  Future<void> delete(int id) => _box.delete(id);
  int nextId() =>
      _box.values.fold<int>(
        0,
        (largest, task) => task.id > largest ? task.id : largest,
      ) +
      1;
}
