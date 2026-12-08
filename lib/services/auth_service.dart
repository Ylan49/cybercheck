import 'package:supabase_flutter/supabase_flutter.dart';

/// Gère les comptes utilisateurs grâce à l'API Supabase :
/// inscription, connexion, déconnexion.
class AuthService {
  final _auth = Supabase.instance.client.auth;

  /// L'utilisateur connecté, ou null si personne n'est connecté
  User? get utilisateur => _auth.currentUser;

  /// Prévient à chaque connexion / déconnexion
  Stream<AuthState> get changements => _auth.onAuthStateChange;

  Future<void> inscrire(String email, String motDePasse) async {
    await _auth.signUp(email: email, password: motDePasse);
  }

  Future<void> connecter(String email, String motDePasse) async {
    await _auth.signInWithPassword(email: email, password: motDePasse);
  }

  Future<void> deconnecter() async {
    await _auth.signOut();
  }

  /// Traduit les erreurs de Supabase (en anglais) en messages clairs
  static String messageErreur(Object erreur) {
    if (erreur is AuthException) {
      final message = erreur.message;
      if (message.contains('Invalid login credentials')) {
        return 'Email ou mot de passe incorrect.';
      }
      if (message.contains('already registered')) {
        return 'Un compte existe déjà avec cet email.';
      }
      if (message.contains('Password should be at least')) {
        return 'Le mot de passe doit contenir au moins 6 caractères.';
      }
      return message;
    }
    return 'Connexion impossible. Vérifiez votre réseau.';
  }
}