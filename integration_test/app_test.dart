// End-to-end test against the Firebase Auth + Firestore EMULATORS.
// It exercises the real AuthService, FirestoreBudgetRepository and the
// real firestore.rules. Nothing touches the production project.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:smart_budget/firebase_options.dart';
import 'package:smart_budget/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8085);
  });

  testWidgets('register, add transactions, set budget, logout, login',
      (tester) async {
    final email = 'e2e${DateTime.now().millisecondsSinceEpoch}@test.local';
    const password = 'Passw0rd!x';

    await tester.pumpWidget(const SmartBudgetApp());
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Se connecter'), findsOneWidget);

    // Register
    await tester.tap(find.text('Créer un compte'));
    await tester.pumpAndSettle();
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), 'Testeur');
    await tester.enterText(fields.at(1), email);
    await tester.enterText(fields.at(2), password);
    await tester.enterText(fields.at(3), password);
    await tester.tap(find.text('Créer le compte'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Aperçu'), findsWidgets, reason: 'HomePage after register');

    // Add an expense via the real form (the reported bug)
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(0), 'Courses');
    await tester.enterText(find.byType(EditableText).at(1), '45,50');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Nouvelle transaction'), findsNothing,
        reason: 'form must close after save');
    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('-45,50 DT'), findsWidgets);

    // Add an income
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Revenu'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).at(0), 'Salaire');
    await tester.enterText(find.byType(EditableText).at(1), '1000');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.byKey(const Key('balance')), findsOneWidget);
    expect(
        (tester.widget(find.byKey(const Key('balance'))) as Text).data,
        '954,50 DT');

    // Budget on Food (limit 50, spent 45.50 -> warning)
    await tester.tap(find.text('Budgets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alimentation'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '50');
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.textContaining('50,00 DT'), findsWidgets);

    // Logout then login: data must persist in Firestore
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(0), email);
    await tester.enterText(find.byType(EditableText).at(1), password);
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    await tester.tap(find.text('Transactions').last);
    await tester.pumpAndSettle();
    expect(find.text('Courses'), findsOneWidget);
    expect(find.text('Salaire'), findsOneWidget);
  });
}
