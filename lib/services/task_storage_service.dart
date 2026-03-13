import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_item.dart';

class TaskStorageService {
  static const String _tasksKey = 'taskflow_tasks';
  static const String _darkModeKey = 'taskflow_dark_mode';

  Future<List<TaskItem>> loadTasks() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawTasks = prefs.getStringList(_tasksKey) ?? <String>[];

    return rawTasks
        .map((String item) => TaskItem.fromMap(jsonDecode(item) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<TaskItem> tasks) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawTasks = tasks
        .map((TaskItem task) => jsonEncode(task.toMap()))
        .toList();

    await prefs.setStringList(_tasksKey, rawTasks);
  }

  Future<bool> loadDarkMode() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool isDarkMode) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDarkMode);
  }
}
