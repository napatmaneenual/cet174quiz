import 'package:cet174quiz/screens/admin/add_edit_quiz_screen.dart';
import 'package:cet174quiz/screens/user/take_quiz_screen.dart';
import 'package:cet174quiz/widgets/app_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart'; // เพิ่ม Import นี้สำหรับแสดงข้อความ

class QuizListScreen extends StatelessWidget {
  final bool isAdmin;
  const QuizListScreen({super.key, required this.isAdmin});

  // --- ฟังก์ชันลบ Quiz พร้อมการยืนยัน ---
  Future<void> _confirmDelete(BuildContext context, String docId) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text(
            'Are you sure you want to delete this quiz? This action cannot be undone.'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          ElevatedButton(
            child: const Text('Delete'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () {
              _deleteQuiz(docId); // เรียกฟังก์ชันลบจริง
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _deleteQuiz(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('quizzes').doc(docId).delete();
      Fluttertoast.showToast(msg: "Quiz deleted successfully");
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to delete quiz: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: CetAppBar(
        title: isAdmin ? 'Manage Quizzes' : 'Quizzes',
        // Show logout button only for regular users on this screen
        showLogoutButton: !isAdmin,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('quizzes').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            // --- Improved Empty State ---
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.quiz_outlined,
                        size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No quizzes available.',
                      style: textTheme.titleMedium
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isAdmin
                          ? 'Tap the \'+\' button to add a new quiz.'
                          : 'Please check back later.',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var quiz = snapshot.data!.docs[index];
              var data = quiz.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 12.0),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 10.0,
                    horizontal: 16.0,
                  ),
                  // --- Added Leading Icon ---
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: const Icon(Icons.quiz_outlined),
                  ),
                  // --- Styled Title ---
                  title: Text(
                    data['title'] ?? 'No Title',
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  // --- Styled Subtitle ---
                  subtitle: Text(
                    '${data['questionCount'] ?? 0} questions • ${data['durationMinutes'] ?? 0} min',
                    style: textTheme.bodyMedium
                        ?.copyWith(color: Colors.grey[700]),
                  ),
                  onTap: () {
                    if (isAdmin) {
                      // Admin navigates to edit screen
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddEditQuizScreen(quizDoc: quiz),
                        ),
                      );
                    } else {
                      // User navigates to take the quiz
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TakeQuizScreen(quizDoc: quiz),
                        ),
                      );
                    }
                  },
                  // Trailing buttons only for Admin
                  trailing: isAdmin
                      ? IconButton(
                          icon: Icon(Icons.delete_outline,
                              color: theme.colorScheme.error),
                          // --- Call _confirmDelete instead of _deleteQuiz ---
                          onPressed: () => _confirmDelete(context, quiz.id),
                        )
                      : Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                ),
              );
            },
          );
        },
      ),
      // Floating Action Button only for Admin
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddEditQuizScreen(),
                  ),
                );
              },
              // --- Styled FAB ---
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}