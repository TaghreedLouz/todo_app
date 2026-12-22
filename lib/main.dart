import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/task.dart';
import 'screens/task_list_screen.dart';
import 'services/notification_service.dart';
import 'services/task_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TaskAdapter());
  }
  final repository = TaskRepository(await Hive.openBox<Task>('tasks'));
  final notifications = NotificationService();
  await notifications.initialize();
  for (final task in repository.all) {
    if (!task.isDone && task.reminderAt != null) {
      await notifications.schedule(task);
    }
  }
  runApp(TodoApp(repository: repository, notifications: notifications));
}

class TodoApp extends StatelessWidget {
  const TodoApp({
    super.key,
    required this.repository,
    required this.notifications,
  });
  final TaskRepository repository;
  final NotificationService notifications;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'مهامي',
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff39746b),
        surface: const Color(0xfff7f8f5),
      ),
      useMaterial3: true,
      fontFamily: 'Arial',
    ),
    home: TaskListScreen(repository: repository, notifications: notifications),
  );
}
