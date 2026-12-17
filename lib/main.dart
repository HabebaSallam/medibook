import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:medibook/app.dart';
import 'package:medibook/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options:DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MediBookApp());
}

class MediBookApp extends StatelessWidget{
  const MediBookApp({super.key});

  @override
  Widget build(BuildContext context){
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StartScreen(),
    );
  }
}