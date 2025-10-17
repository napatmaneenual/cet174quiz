import 'package:cet174quiz/screens/admin/admin_dashboard_screen.dart';
import 'package:cet174quiz/screens/auth/login_screen.dart';
import 'package:cet174quiz/screens/user/quiz_list_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // ถ้ายังไม่มีสถานะการล็อกอิน (กำลังโหลด)
        if (!snapshot.hasData) {
          return const LoginScreen();
        }

        // --- Start of Edited Code ---
        // Added debugging prints to see what's happening inside the FutureBuilder.

        print("User is logged in with UID: ${snapshot.data!.uid}");
        print("Now checking Firestore for user role...");

        // ถ้ามีข้อมูล user แสดงว่าล็อกอินแล้ว
        // ให้ไปตรวจสอบ role จาก Firestore
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(snapshot.data!.uid)
              .get(),
          builder: (context, userSnapshot) {
            
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              print("Waiting for Firestore data...");
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }

            if (userSnapshot.hasError) {
              // พิมพ์ Error ออกมาให้เห็น
              print("!!! Firestore Error: ${userSnapshot.error}");
              return const LoginScreen(); // ถ้า Error ให้กลับไปหน้า Login
            }

            if (!userSnapshot.data!.exists) {
              // พิมพ์บอกว่าหา Document ไม่เจอ
              print("!!! Document does not exist in Firestore for this user.");
              return const LoginScreen();
            }

            // ดึง role จากข้อมูล user
            final userRole = userSnapshot.data!.get('role');
            print("Firestore check complete. User role is: $userRole");

            // เช็ค role แล้วส่งไปยังหน้าที่ถูกต้อง
            if (userRole == 'admin') {
              print("Redirecting to Admin Dashboard...");
              return const AdminDashboardScreen();
            } else {
              print("Redirecting to User Quiz List...");
              return const QuizListScreen(isAdmin: false);
            }
          },
        );
        // --- End of Edited Code ---
      },
    );
  }
}