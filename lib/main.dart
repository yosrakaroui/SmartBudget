import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/auth_gate.dart';
import 'services/budget_repository.dart';
import 'services/firestore_budget_repository.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SmartBudgetApp());
}

class SmartBudgetApp extends StatelessWidget {
  const SmartBudgetApp({super.key, this.authProvider, this.repositoryFactory});

  /// Injectable for tests; defaults to a Firebase-backed provider.
  final AuthProvider? authProvider;

  /// Injectable for tests; defaults to Firestore.
  final BudgetRepositoryFactory? repositoryFactory;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(),
        ),
        Provider<BudgetRepositoryFactory>.value(
          value: repositoryFactory ?? (uid) => FirestoreBudgetRepository(uid),
        ),
      ],
      child: MaterialApp(
        title: 'SmartBudget',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const AuthGate(),
      ),
    );
  }
}