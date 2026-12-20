import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/budget_provider.dart';
import '../services/budget_repository.dart';
import 'auth/login_page.dart';
import 'home/home_page.dart';

/// Chooses LoginPage or HomePage from the Firebase session.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<User?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<AuthProvider>().authStateChanges;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = snapshot.data;
        if (user == null) return const LoginPage();
        // One BudgetProvider per signed-in user; rebuilt on account change.
        return ChangeNotifierProvider<BudgetProvider>(
          key: ValueKey(user.uid),
          create: (ctx) =>
              BudgetProvider(ctx.read<BudgetRepositoryFactory>()(user.uid)),
          child: const HomePage(),
        );
      },
    );
  }
}