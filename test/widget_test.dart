import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_budget/main.dart';
import 'package:smart_budget/models/auth_failure.dart';
import 'package:smart_budget/providers/auth_provider.dart';
import 'package:smart_budget/services/auth_service.dart';
import 'package:smart_budget/utils/validators.dart';

class FakeAuthService extends AuthService {
  final _controller = StreamController<User?>.broadcast();

  @override
  Stream<User?> get authStateChanges async* {
    yield null;
    yield* _controller.stream;
  }

  @override
  User? get currentUser => null;

  @override
  Future<void> signIn({required String email, required String password}) async {
    throw const AuthFailure('E-mail ou mot de passe incorrect.');
  }
}

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('a@b.co'), isNull);
    });
    test('newPassword needs 8 chars', () {
      expect(Validators.newPassword('1234567'), isNotNull);
      expect(Validators.newPassword('12345678'), isNull);
    });
    test('confirmPassword', () {
      final v = Validators.confirmPassword(() => 'secret123');
      expect(v('other'), isNotNull);
      expect(v('secret123'), isNull);
    });
  });

  testWidgets('shows LoginPage when signed out and an error on failure',
      (tester) async {
    await tester.pumpWidget(
        SmartBudgetApp(authProvider: AuthProvider(service: FakeAuthService())));
    await tester.pumpAndSettle();
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(0), 'a@b.co');
    await tester.enterText(find.byType(EditableText).at(1), 'pw');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);
  });
}