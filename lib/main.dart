import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'auth_screen.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  debugPrint('Firebase Connected Successfully');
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
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const DashboardScreen();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}

class TaskItem {
  String? id; 
  String title;
  bool isCompleted;

  TaskItem({this.id, required this.title, this.isCompleted = false});
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _textController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  // CREATE: Adds a brand new task to Firestore tied to the logged-in user
  Future<void> addTaskToFirebase(String title) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('Error: No authenticated user found.');
      return;
    }

    try {
      await _firestore.collection('tasks').add({
        'title': title,
        'completed': false,
        'createdAt': Timestamp.now(),
        'userId': user.uid, 
      });
      debugPrint('Task added to Firebase');
    } catch (e) {
      developer.log('Firebase write failed', error: e, name: 'firestore.tasks');
    }
  }

  // UPDATE: Modifies task properties on Firestore using its document ID
  Future<void> _updateTaskInFirebase(TaskItem task) async {
    if (task.id == null) return;
    try {
      await _firestore.collection('tasks').doc(task.id).update({
        'title': task.title,
        'completed': task.isCompleted,
      });
      debugPrint('Task updated in Firebase');
    } catch (e) {
      developer.log('Failed to update task: $e', name: 'firestore.tasks');
    }
  }

  // DELETE: Removes a task completely from Firestore using its document ID
  Future<void> _deleteTaskFromFirebase(String? taskId) async {
    if (taskId == null) return;
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
      debugPrint('Task deleted from Firebase');
    } catch (e) {
      developer.log('Failed to delete task: $e', name: 'firestore.tasks');
    }
  }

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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final text = _textController.text.trim();
                if (text.isEmpty) return;

                if (isRenaming) {
                  taskToRename.title = text;
                  await _updateTaskInFirebase(taskToRename);
                } else {
                  await addTaskToFirebase(text);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(isRenaming ? 'Save' : 'Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final currentUser = FirebaseAuth.instance.currentUser;
    final userEmail = currentUser?.email ?? 'Explorer';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tide Task Manager 🌊',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.8),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
          const SizedBox(width: 8),
        ],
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
                    color: Colors.black.withAlpha(38),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, $userEmail 🌊',
                    style: const TextStyle(fontSize: 16, color: Colors.white70, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ride the Wave of Productivity',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Click on any task card to edit its description or complete it.',
                    style: TextStyle(color: Colors.white.withAlpha(230), fontSize: 13),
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
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('tasks')
                    .where('userId', isEqualTo: currentUser?.uid ?? '')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Something went wrong matching horizons.'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final taskDocs = snapshot.data?.docs ?? [];
                  
                  if (taskDocs.isEmpty) {
                    return Center(
                      child: Text(
                        'The horizon is clear! No remaining tasks.',
                        style: TextStyle(color: Colors.grey[500], fontSize: 15),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: taskDocs.length,
                    itemBuilder: (context, index) {
                      final doc = taskDocs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      
                      final currentTask = TaskItem(
                        id: doc.id,
                        title: data['title'] ?? '',
                        isCompleted: data['completed'] ?? false,
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(isDarkMode ? 76 : 10),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Theme.of(context).cardColor,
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
                                  currentTask.isCompleted = newValue ?? false;
                                  _updateTaskInFirebase(currentTask);
                                },
                              ),
                            ),
                            title: Text(
                              currentTask.title,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                decoration: currentTask.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                                color: currentTask.isCompleted
                                    ? Colors.grey.withAlpha(178)
                                    : (isDarkMode ? Colors.white : Colors.black87),
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
                              onPressed: () {
                                _deleteTaskFromFirebase(currentTask.id);
                              },
                            ),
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
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => _showTaskDialog(),
        backgroundColor: isDarkMode ? const Color(0xFF83C5BE) : const Color(0xFF006D77),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    );
  }
}