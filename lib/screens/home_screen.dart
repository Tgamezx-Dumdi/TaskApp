import 'package:flutter/material.dart';

import '../models/task_item.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/task_card.dart';
import 'add_edit_task_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.tasks,
    required this.onTasksChanged,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final List<TaskItem> tasks;
  final ValueChanged<List<TaskItem>> onTasksChanged;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _statusFilter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TaskItem> get _filteredTasks {
    final String query = _searchController.text.trim().toLowerCase();
    return widget.tasks.where((TaskItem task) {
      final bool matchesQuery = task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query) ||
          task.category.toLowerCase().contains(query);

      final bool matchesStatus = switch (_statusFilter) {
        'Completed' => task.isCompleted,
        'Pending' => !task.isCompleted,
        _ => true,
      };

      return matchesQuery && matchesStatus;
    }).toList()
      ..sort((TaskItem a, TaskItem b) => a.dueDate.compareTo(b.dueDate));
  }

  int get _completedCount => widget.tasks.where((TaskItem task) => task.isCompleted).length;
  int get _pendingCount => widget.tasks.where((TaskItem task) => !task.isCompleted).length;
  int get _highPriorityCount => widget.tasks.where((TaskItem task) => task.priority == 'High').length;

  Future<void> _openAddTask([TaskItem? existingTask]) async {
    final TaskItem? result = await Navigator.of(context).push<TaskItem>(
      MaterialPageRoute<TaskItem>(
        builder: (_) => AddEditTaskScreen(existingTask: existingTask),
      ),
    );

    if (result == null) {
      return;
    }

    final List<TaskItem> updated = List<TaskItem>.from(widget.tasks);
    final int index = updated.indexWhere((TaskItem task) => task.id == result.id);

    if (index >= 0) {
      updated[index] = result;
    } else {
      updated.add(result);
    }

    widget.onTasksChanged(updated);
  }

  void _toggleComplete(TaskItem target) {
    final List<TaskItem> updated = widget.tasks
        .map(
          (TaskItem task) => task.id == target.id
              ? task.copyWith(isCompleted: !task.isCompleted)
              : task,
        )
        .toList();

    widget.onTasksChanged(updated);
  }

  void _deleteTask(TaskItem target) {
    final List<TaskItem> updated = widget.tasks.where((TaskItem task) => task.id != target.id).toList();
    widget.onTasksChanged(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task deleted')),
    );
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          isDarkMode: widget.isDarkMode,
          onThemeChanged: widget.onThemeChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<TaskItem> visibleTasks = _filteredTasks;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskFlow'),
        actions: <Widget>[
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTask,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      colorScheme.primary,
                      colorScheme.primaryContainer,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Stay organized',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Track personal, work, and study tasks in one place.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onPrimary.withOpacity(0.92),
                          ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StatTile(label: 'Total', value: widget.tasks.length.toString()),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(label: 'Pending', value: _pendingCount.toString()),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(label: 'Done', value: _completedCount.toString()),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(label: 'High', value: _highPriorityCount.toString()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search tasks, category, description...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  const Text(
                    'Filter:',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _statusFilter,
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(value: 'All', child: Text('All')),
                      DropdownMenuItem<String>(value: 'Pending', child: Text('Pending')),
                      DropdownMenuItem<String>(value: 'Completed', child: Text('Completed')),
                    ],
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() {
                          _statusFilter = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: visibleTasks.isEmpty
                    ? const EmptyStateCard()
                    : ListView.builder(
                        itemCount: visibleTasks.length,
                        itemBuilder: (BuildContext context, int index) {
                          final TaskItem task = visibleTasks[index];
                          return TaskCard(
                            task: task,
                            onToggleComplete: () => _toggleComplete(task),
                            onEdit: () => _openAddTask(task),
                            onDelete: () => _deleteTask(task),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
