import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'task.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive and prepare it for Flutter
  await Hive.initFlutter();

  // Register the adapter so Hive knows how to store Task objects
  Hive.registerAdapter(TaskAdapter());

  // Open a typed box that will store Task objects
  await Hive.openBox<Task>('tasksBox');

  runApp(const TwoDosApp());
}

class TwoDosApp extends StatelessWidget {
  const TwoDosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TwoDos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const TodoHomePage(),
    );
  }
}

class TodoHomePage extends StatelessWidget {
  const TodoHomePage({super.key});

  Box<Task> get taskBox => Hive.box<Task>('tasksBox');

  /// Shows a dialog used for both adding and editing tasks
  void _showTaskDialog(BuildContext context, {Task? existingTask}) {
    final textController = TextEditingController(
      text: existingTask?.title ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existingTask == null ? 'New Task' : 'Edit Task'),
          content: TextField(
            controller: textController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter task title',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final text = textController.text.trim();
                if (text.isEmpty) return;

                if (existingTask == null) {
                  // Create and store a new task
                  taskBox.add(Task(title: text));
                } else {
                  // Update the existing task
                  existingTask.title = text;
                  existingTask.save();
                }

                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TwoDos'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What tasks do you have for today?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 12),

            // Add Task Button
            Center(
              child: IconButton(
                iconSize: 40,
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _showTaskDialog(context),
              ),
            ),

            const SizedBox(height: 16),

            // Task List
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: taskBox.listenable(),
                builder: (context, Box<Task> box, _) {
                  if (box.isEmpty) {
                    return const Center(
                      child: Text(
                        'No tasks yet. Add one 👆',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, index) {
                      final task = box.getAt(index)!;

                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: task.isCompleted,
                            onChanged: (value) {
                              task.isCompleted = value ?? false;
                              task.save();
                            },
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _showTaskDialog(
                                  context,
                                  existingTask: task,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => task.delete(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
