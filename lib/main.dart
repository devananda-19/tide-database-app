import 'package:flutter/material.dart';
import 'app_theme.dart';

void main() {
  runApp(const TideTaskManager());
}

class TideTaskManager extends StatelessWidget {
  const TideTaskManager({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tide Task Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const DashboardScreen(),
    );
  }
}

class TaskItem {
  String title;
  bool isCompleted;

  TaskItem({required this.title, this.isCompleted = false});
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<TaskItem> _tasks = [
    TaskItem(title: 'Review Figma Design Specs', isCompleted: true),
    TaskItem(title: 'Set up App Color Theme'),
    TaskItem(title: 'Build Task Manager Dashboard Layout'),
  ];

  final TextEditingController _textController = TextEditingController();

  void _showTaskDialog({TaskItem? taskToRename}) {
    final isRenaming = taskToRename != null;
    _textController.text = isRenaming ? taskToRename.title : '';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(isRenaming ? 'Rename Task' : 'Add New Task'),
          content: TextField(
            controller: _textController,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter task description...',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                if (_textController.text.trim().isEmpty) return;
                setState(() {
                  if (isRenaming) {
                    taskToRename.title = _textController.text.trim();
                  } else {
                    _tasks.add(TaskItem(title: _textController.text.trim()));
                  }
                });
                Navigator.pop(context);
              },
              child: Text(isRenaming ? 'Save' : 'Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tide Task Manager 🌊',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Wave Status Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode 
                    ? [const Color(0xFF006D77), const Color(0xFF142B3B)]
                    : [const Color(0xFF006D77), const Color(0xFF83C5BE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ride the Wave of Productivity',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Click on any task card to edit its description or complete it.',
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Active Tasks Pool',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            const SizedBox(height: 16),
            // Task List Setup
            Expanded(
              child: _tasks.isEmpty
                  ? Center(
                      child: Text(
                        'The horizon is clear! No remaining tasks.',
                        style: TextStyle(color: Colors.grey[500], fontSize: 15),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _tasks.length,
                      itemBuilder: (context, index) {
                        final currentTask = _tasks[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ListTile(
                              onTap: () => _showTaskDialog(taskToRename: currentTask),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                              leading: Transform.scale(
                                scale: 1.2,
                                child: Checkbox(
                                  value: currentTask.isCompleted,
                                  activeColor: isDarkMode ? const Color(0xFF83C5BE) : const Color(0xFF006D77),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                  onChanged: (bool? newValue) {
                                    setState(() {
                                      currentTask.isCompleted = newValue ?? false;
                                    });
                                  },
                                ),
                              ),
                              title: Text(
                                currentTask.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  decoration: currentTask.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: currentTask.isCompleted 
                                      ? Colors.grey.withOpacity(0.7) 
                                      : (isDarkMode ? Colors.white : Colors.black87),
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                                onPressed: () {
                                  setState(() {
                                    _tasks.removeAt(index);
                                  });
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => _showTaskDialog(),
        backgroundColor: isDarkMode ? const Color(0xFF83C5BE) : const Color(0xFF006D77),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    );
  }
}