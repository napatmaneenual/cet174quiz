import 'package:cet174quiz/widgets/app_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Add 'intl' package to pubspec.yaml

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: const CetAppBar(title: 'Statistics'),
      body: StreamBuilder<QuerySnapshot>(
        // Order by timestamp to show the most recent first
        stream: FirebaseFirestore.instance
            .collection('results')
            .orderBy('timestamp', descending: true)
            .snapshots(),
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
                    Icon(Icons.query_stats, size: 80, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No results found.',
                      style: textTheme.titleMedium
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Quiz results will appear here once users complete them.',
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
            // Add padding to the list
            padding: const EdgeInsets.all(16.0),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var result = snapshot.data!.docs[index];
              var data = result.data() as Map<String, dynamic>;

              // Format timestamp for display
              String formattedDate = 'Date not available';
              if (data['timestamp'] != null) {
                Timestamp ts = data['timestamp'];
                formattedDate =
                    DateFormat('yyyy-MM-dd – kk:mm').format(ts.toDate());
              }

              return Card(
                // Use only bottom margin for spacing
                margin: const EdgeInsets.only(bottom: 12.0),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  // Styled leading avatar
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: Text(
                      '${data['score']}/${data['totalQuestions']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  // Styled title
                  title: Text(
                    data['quizTitle'] ?? 'Unknown Quiz',
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  // Styled subtitle
                  subtitle: Text(
                    '${data['userEmail'] ?? 'Unknown User'}\n$formattedDate',
                    style: textTheme.bodyMedium
                        ?.copyWith(color: Colors.grey[700]),
                  ),
                  isThreeLine: true,
                  // Add padding inside the tile
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12.0,
                    horizontal: 16.0,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}