import 'package:cet174quiz/screens/auth_gate.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart'; // ไฟล์นี้จะถูกสร้างอัตโนมัติเมื่อเชื่อม Firebase

void main() async {
  // ตรวจสอบให้แน่ใจว่า Widget ทั้งหมดถูกเตรียมพร้อมก่อนเริ่มแอป
  WidgetsFlutterBinding.ensureInitialized();
  // เชื่อมต่อกับ Firebase Project
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CET QUIZ 174',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // AuthGate จะเป็นตัวเช็คว่าควรแสดงหน้า Login หรือหน้าหลัก
      home: const AuthGate(),
    );
  }
}