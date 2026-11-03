/// Form field validators. They return a French error message or `null`.
class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _usernameRegex = RegExp(r'^[a-zA-Z0-9_.-]{3,32}$');

  static String? required(String? value, {String field = 'Ce champ'}) =>
      (value == null || value.trim().isEmpty) ? '$field est requis' : null;

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return "L'email est requis";
    return _emailRegex.hasMatch(value.trim()) ? null : 'Email invalide';
  }

  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Le nom d'utilisateur est requis";
    }
    return _usernameRegex.hasMatch(value.trim())
        ? null
        : '3 à 32 caractères : lettres, chiffres, . _ -';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est requis';
    return value.length < 8 ? '8 caractères minimum' : null;
  }

  static String? Function(String?) confirm(String Function() original) =>
      (value) =>
          value != original() ? 'Les mots de passe ne correspondent pas' : null;
}
