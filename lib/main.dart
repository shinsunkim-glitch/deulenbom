import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'models/app_state.dart';
import 'views/auth/user_select_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const DeulenbomApp());
}

class DeulenbomApp extends StatelessWidget {
  const DeulenbomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: '들엔봄',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const UserSelectView(),
      ),
    );
  }
}
