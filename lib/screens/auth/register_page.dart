import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/auth_failure.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/auth_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.read<AuthProvider>().register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
          );
      // Firebase signs the user in; AuthGate swaps to HomePage.
      navigator.popUntil((route) => route.isFirst);
    } on AuthFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().isLoading;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: AuthCard(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppLogo(),
              const SizedBox(height: 24),
              CustomTextField(
                controller: _name,
                label: 'Nom',
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.requiredField(v, 'Le nom'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _email,
                label: 'E-mail',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _password,
                label: 'Mot de passe',
                icon: Icons.lock_outline,
                isPassword: true,
                validator: Validators.newPassword,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _confirm,
                label: 'Confirmation',
                icon: Icons.lock_outline,
                isPassword: true,
                validator: Validators.confirmPassword(() => _password.text),
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: 'Créer le compte',
                isLoading: loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}