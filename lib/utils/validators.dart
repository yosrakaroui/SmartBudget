import 'formatters.dart';

class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? requiredField(String? value, [String label = 'Ce champ']) {
    if (value == null || value.trim().isEmpty) return '$label est requis.';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return "L'e-mail est requis.";
    if (!_emailRegex.hasMatch(value.trim())) return 'E-mail invalide.';
    return null;
  }

  static String? amount(String? value) {
    final parsed = Formatters.parseAmount(value);
    if (parsed == null) return 'Montant invalide.';
    if (parsed <= 0) return 'Le montant doit être positif.';
    return null;
  }

  static String? passwordNotEmpty(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est requis.';
    return null;
  }

  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est requis.';
    if (value.length < 8) return 'Au moins 8 caractÃ¨res.';
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) return 'Confirmez le mot de passe.';
      if (value != original()) return 'Les mots de passe ne correspondent pas.';
      return null;
    };
  }
}