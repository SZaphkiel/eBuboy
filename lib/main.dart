import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/feed/application/feed_providers.dart';
import 'features/feed/presentation/feed_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kUseFirebase) {
    // After `flutterfire configure`, pass
    // `options: DefaultFirebaseOptions.currentPlatform` here.
    await Firebase.initializeApp();
  }
  runApp(const ProviderScope(child: EBarangayApp()));
}

class EBarangayApp extends StatelessWidget {
  const EBarangayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eBarangay',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      home: const FeedScreen(),
    );
  }
}
