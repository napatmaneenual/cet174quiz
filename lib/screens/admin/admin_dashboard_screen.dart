import 'package:cet174quiz/screens/admin/statistics_screen.dart';
import 'package:cet174quiz/screens/user/quiz_list_screen.dart';
import 'package:cet174quiz/widgets/app_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // Helper function to create dashboard cards
  Widget _buildInfoCard(BuildContext context, String title,
      Stream<QuerySnapshot> stream, IconData icon) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 36),
            const SizedBox(height: 10),
            StreamBuilder<QuerySnapshot>(
              stream: stream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }
                return Text(
                  snapshot.data!.docs.length.toString(),
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                );
              },
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style:
                  textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to create menu items
  Widget _buildMenuItem(BuildContext context, String title, String subtitle,
      IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.onPrimaryContainer,
          child: Icon(icon),
        ),
        title: Text(title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle,
            style: textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: const CetAppBar(title: 'Admin Dashboard'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0), // Add more bottom padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align titles to the left
          children: [
            // --- Header ---
            Text(
              "Dashboard",
              style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Overview of your quiz application.",
              style: textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // --- Info Cards Section ---
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true, // Important when in a Column
              physics: const NeverScrollableScrollPhysics(), // Disable grid scrolling
              children: [
                _buildInfoCard(
                  context,
                  'Total Users',
                  FirebaseFirestore.instance.collection('users').snapshots(),
                  Icons.people_alt_outlined,
                ),
                _buildInfoCard(
                  context,
                  'Total Quizzes',
                  FirebaseFirestore.instance.collection('quizzes').snapshots(),
                  Icons.quiz_outlined,
                ),
              ],
            ),
            const SizedBox(height: 30),

            // --- Menu Section ---
            Text(
              "Management",
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildMenuItem(
              context,
              'Manage Quizzes',
              'Create, edit, delete',
              Icons.edit_note, // Changed icon
              () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const QuizListScreen(isAdmin: true)),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuItem(
              context,
              'View Statistics',
              'Scores and performance',
              Icons.bar_chart_rounded, // Changed icon
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatisticsScreen()),
              ),
            ),
            const Spacer(),

            // --- Logout Button ---
            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              onPressed: () => FirebaseAuth.instance.signOut(),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error, // Use theme color
                foregroundColor: theme.colorScheme.onError, // Use theme color
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder( // Add rounded corners
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}