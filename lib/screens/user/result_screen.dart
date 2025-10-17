import 'package:cet174quiz/screens/auth_gate.dart';
import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;

  const ResultScreen({super.key, required this.score, required this.totalQuestions});

  // --- Helper function to get color based on score ---
  Color _getScoreColor(double percentage) {
    if (percentage >= 0.8) {
      return Colors.green; // High score
    } else if (percentage >= 0.5) {
      return Colors.orange; // Medium score
    } else {
      return Colors.red; // Low score
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- คำนวณเปอร์เซ็นต์และสี ---
    final double percentage = totalQuestions > 0 ? score / totalQuestions : 0;
    final Color scoreColor = _getScoreColor(percentage);

    return Scaffold(
      body: Center(
        // --- 1. เพิ่ม Padding รอบๆ ---
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- 2. เพิ่มไอคอนแสดงความยินดี ---
              Icon(
                Icons.emoji_events,
                color: scoreColor,
                size: 100,
              ),
              const SizedBox(height: 24),

              // --- 3. ใช้ TextStyle เดิม (ปลอดภัย) ---
              const Text(
                'Quiz Completed!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Text(
                'Your Score:',
                style: TextStyle(fontSize: 20, color: Colors.grey[700]),
              ),
              const SizedBox(height: 10),

              // --- 4. ใช้ TextStyle เดิม แต่เปลี่ยนสีตามคะแนน ---
              Text(
                '$score / $totalQuestions',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: scoreColor, // <-- ใช้สีแบบไดนามิก
                ),
              ),
              const SizedBox(height: 40),

              // --- 5. ตกแต่งปุ่มให้สวยงามขึ้น ---
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthGate()),
                    (Route<dynamic> route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  // ใช้สีฟ้าเดิมจากโค้ดของคุณเพื่อความปลอดภัย
                  backgroundColor: Colors.blue, 
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}