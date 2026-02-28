import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  void toggleTheme() => setState(() => isDark = !isDark);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? ThemeData.dark() : ThemeData.light(),
      home: TaskHomePage(toggleTheme: toggleTheme),
    );
  }
}

class Task {
  String title;
  String category;
  String priority;
  DateTime dueDate;
  bool isDone;

  Task({
    required this.title,
    required this.category,
    required this.priority,
    required this.dueDate,
    this.isDone = false,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'priority': priority,
        'dueDate': dueDate.toIso8601String(),
        'isDone': isDone,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        title: json['title'],
        category: json['category'],
        priority: json['priority'],
        dueDate: DateTime.parse(json['dueDate']),
        isDone: json['isDone'],
      );
}

class TaskHomePage extends StatefulWidget {
  final VoidCallback toggleTheme;
  const TaskHomePage({super.key, required this.toggleTheme});

  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  List<Task> tasks = [];
  final controller = TextEditingController();
  int? editingIndex;

  String selectedCategory = "Work";
  String selectedPriority = "Medium";
  DateTime selectedDate = DateTime.now();

  final categories = ["Work", "Study", "Personal"];
  final priorities = ["Low", "Medium", "High"];

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      "tasks",
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString("tasks");
    if (data != null) {
      final decoded = jsonDecode(data);
      setState(() {
        tasks = decoded.map<Task>((e) => Task.fromJson(e)).toList();
      });
    }
  }

  void addOrEditTask() {
    if (controller.text.isEmpty) return;

    setState(() {
      if (editingIndex == null) {
        tasks.add(Task(
          title: controller.text,
          category: selectedCategory,
          priority: selectedPriority,
          dueDate: selectedDate,
        ));
      } else {
        tasks[editingIndex!] = Task(
          title: controller.text,
          category: selectedCategory,
          priority: selectedPriority,
          dueDate: selectedDate,
          isDone: tasks[editingIndex!].isDone,
        );
        editingIndex = null;
      }

      controller.clear();
    });

    saveTasks();
  }

  void deleteTask(int index) {
    setState(() => tasks.removeAt(index));
    saveTasks();
  }

  void toggleTask(int index) {
    setState(() => tasks[index].isDone = !tasks[index].isDone);
    saveTasks();
  }

  void pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Color priorityColor(String p) {
    if (p == "High") return Colors.red;
    if (p == "Medium") return Colors.orange;
    return Colors.green;
  }

  Color dueDateColor(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (taskDate.isBefore(today)) {
      return Colors.red;
    } else if (taskDate == today) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  Widget buildStatCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Text(
            "$count",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int completed = tasks.where((t) => t.isDone).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: addOrEditTask,
        child: Icon(editingIndex == null ? Icons.add : Icons.check),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
            height: 180,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo, Colors.purple],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Daily Productivity",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.dark_mode, color: Colors.white),
                  onPressed: widget.toggleTheme,
                )
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildStatCard("Total", tasks.length, Colors.blue),
                buildStatCard("Completed", completed, Colors.green),
                buildStatCard(
                    "Pending", tasks.length - completed, Colors.orange),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: "Enter task title",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    DropdownButton<String>(
                      value: selectedCategory,
                      items: categories
                          .map((e) =>
                              DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) =>
                          setState(() => selectedCategory = val!),
                    ),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: selectedPriority,
                      items: priorities
                          .map((e) =>
                              DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) =>
                          setState(() => selectedPriority = val!),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: pickDate,
                      child: Text(
                          DateFormat.yMMMd().format(selectedDate)),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];

                int daysLeft =
                    task.dueDate.difference(DateTime.now()).inDays;

                String dueText;
                if (daysLeft < 0) {
                  dueText =
                      "Overdue by ${daysLeft.abs()} days";
                } else if (daysLeft == 0) {
                  dueText = "Due Today";
                } else {
                  dueText = "$daysLeft days left";
                }

                return Dismissible(
                  key: Key(task.title + index.toString()),
                  onDismissed: (_) => deleteTask(index),
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 5),
                    child: ListTile(
                      leading: Checkbox(
                        value: task.isDone,
                        onChanged: (_) => toggleTask(index),
                      ),
                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                              "${task.category} • ${task.priority}"),
                          const SizedBox(height: 4),
                          Text(
                            "$dueText • ${DateFormat.yMMMd().format(task.dueDate)}",
                            style: TextStyle(
                              color:
                                  dueDateColor(task.dueDate),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => deleteTask(index),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}