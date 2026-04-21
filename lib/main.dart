import "package:firebase_core/firebase_core.dart";
import "package:flutter/material.dart";

import "firebase_options.dart";
import "screens/home_screen.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KahootMvpApp());
}

class KahootMvpApp extends StatelessWidget {
  const KahootMvpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Kahoot MVP",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF46178F)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
