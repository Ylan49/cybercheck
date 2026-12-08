import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../services/password_tools.dart';
import '../services/pwned_service.dart';
import '../widgets/champ_mot_de_passe.dart';

/// Écran de connexion et d'inscription (API Supabase).
/// Il s'intègre au gestionnaire de mots de passe du système :
/// le téléphone propose d'enregistrer les identifiants CyberCheck,
/// puis les remplit automatiquement.
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  final _auth = AuthService();
  final _pwned = PwnedService();
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  /// Vérifications simples avant d'appeler Supabase
  String? _validerChamps() {
    if (!_email.text.contains('@')) return 'Adresse email invalide.';
    if (_motDePasse.text.isEmpty) return 'Saisissez un mot de passe.';
    return null;
  }

  /// Lance une action (connexion ou inscription) en gérant
  /// le chargement et les erreurs au même endroit (pas de copier-coller)
  Future<void> _executer(Future<void> Function() action) async {
    final erreurChamps = _validerChamps();
    if (erreurChamps != null) {
      setState(() => _erreur = erreurChamps);
      return;
    }
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await action();
      // Connexion réussie : on signale au système que la saisie est
      // terminée, il propose alors d'enregistrer les identifiants
      TextInput.finishAutofillContext();
    } catch (e) {
      if (mounted) setState(() => _erreur = AuthService.messageErreur(e));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  Future<void> _connecter() => _executer(
          () => _auth.connecter(_email.text.trim(), _motDePasse.text));

  /// Inscription : on refuse un mot de passe faible ou déjà fuité
  Future<void> _inscrire() => _executer(() async {
    final mdp = _motDePasse.text;
    if (PasswordTools.calculerNiveau(mdp) == NiveauScore.faible) {
      throw AuthException('Mot de passe trop faible : ajoutez de la '
          'longueur, des majuscules, des chiffres ou des symboles.');
    }
    if (await _pwned.nombreDeFuites(mdp) > 0) {
      throw AuthException(
          'Ce mot de passe a déjà fuité : choisissez-en un autre.');
    }
    await _auth.inscrire(_email.text.trim(), mdp);
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            // largeur limitée : reste lisible sur tablette et PC
            constraints: const BoxConstraints(maxWidth: 400),
            // AutofillGroup : l'email et le mot de passe sont remplis
            // ensemble par le gestionnaire de mots de passe du système
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.shield,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    'CyberCheck',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Text(
                    'Protégez vos comptes en ligne',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    // indique au système que ce champ est l'identifiant
                    autofillHints: const [
                      AutofillHints.email,
                      AutofillHints.username,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ChampMotDePasse(
                    controleur: _motDePasse,
                    onSubmitted: (_) => _connecter(), // touche Entrée
                    avecIconeCadenas: true,
                    // indique au système que ce champ est le mot de passe
                    autofillHints: const [AutofillHints.password],
                  ),
                  const SizedBox(height: 16),
                  if (_erreur != null)
                    Text(
                      _erreur!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  const SizedBox(height: 16),
                  if (_enCours)
                    const Center(child: CircularProgressIndicator())
                  else ...[
                    FilledButton(
                      onPressed: _connecter,
                      child: const Text('Se connecter'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _inscrire,
                      child: const Text('Créer un compte'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}