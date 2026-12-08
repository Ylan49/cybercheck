import 'package:flutter/material.dart';
import '../models/compte_enregistre.dart';
import '../services/chiffrement_service.dart';
import '../services/password_tools.dart';
import '../services/pwned_service.dart';
import '../storage/hive_storage.dart';
import '../widgets/barre_score.dart';
import '../widgets/carte_resultat.dart';
import '../widgets/champ_mot_de_passe.dart';
import '../widgets/contenu_defilant.dart';

/// Écran qui ajoute un compte au coffre :
/// robustesse en direct (local), vérification des fuites (API Pwned
/// Passwords), puis enregistrement du mot de passe chiffré (AES).
/// Une colonne sur téléphone, deux colonnes sur grand écran.
class AjouterCompteScreen extends StatefulWidget {
  const AjouterCompteScreen({super.key});

  @override
  State<AjouterCompteScreen> createState() => _AjouterCompteScreenState();
}

class _AjouterCompteScreenState extends State<AjouterCompteScreen> {
  final _service = TextEditingController();
  final _identifiant = TextEditingController();
  final _motDePasse = TextEditingController();
  final _pwned = PwnedService();
  bool _enCours = false;
  String? _erreur;
  ({String service, int fuites})? _resultat; // dernier compte enregistré

  /// Largeur à partir de laquelle on passe en deux colonnes
  static const _largeurDeuxColonnes = 700.0;

  @override
  void dispose() {
    _service.dispose();
    _identifiant.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  /// Efface le résultat précédent dès que l'utilisateur modifie le formulaire
  void _effacerResultat() => setState(() {
    _resultat = null;
    _erreur = null;
  });

  /// Remplit le champ avec un mot de passe généré
  void _genererMotDePasse() {
    _motDePasse.text = PasswordTools.generer();
    _effacerResultat();
  }

  /// Vérifie les fuites, chiffre le mot de passe et enregistre le compte.
  /// Un mot de passe déjà fuité est enregistré avec un avertissement.
  Future<void> _enregistrer() async {
    final service = _service.text.trim();
    final identifiant = _identifiant.text.trim();
    final motDePasse = _motDePasse.text;
    if (service.isEmpty || identifiant.isEmpty || motDePasse.isEmpty) {
      setState(() => _erreur =
      "Remplissez le service, l'identifiant et le mot de passe.");
      return;
    }

    setState(() {
      _enCours = true;
      _erreur = null;
      _resultat = null;
    });
    try {
      final fuites = await _pwned.nombreDeFuites(motDePasse);
      final compte = CompteEnregistre(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        service: service,
        identifiant: identifiant,
        // Le mot de passe est chiffré AVANT d'être enregistré
        motDePasseChiffre:
        await ChiffrementService.instance.chiffrer(motDePasse),
        fuites: fuites,
        date: DateTime.now(),
      );
      await HiveStorage.ajouter(compte);

      if (!mounted) return;
      setState(() => _resultat = (service: service, fuites: fuites));
      _service.clear();
      _identifiant.clear();
      _motDePasse.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() => _erreur = 'Connexion requise : la vérification des '
          'fuites est nécessaire pour ajouter un compte.');
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  /// Les champs, la barre de score et le bouton
  Widget _buildFormulaire() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _service,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => _effacerResultat(),
          decoration: const InputDecoration(
            labelText: 'Service (ex. Netflix, Free…)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.apps),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _identifiant,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) => _effacerResultat(),
          decoration: const InputDecoration(
            labelText: 'Email ou identifiant',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        ChampMotDePasse(
          controleur: _motDePasse,
          onChanged: (_) => _effacerResultat(),
          onSubmitted: (_) => _enregistrer(), // touche Entrée
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _genererMotDePasse,
            icon: const Icon(Icons.auto_fix_high),
            label: const Text('Générer un mot de passe sûr'),
          ),
        ),
        if (_motDePasse.text.isNotEmpty)
          BarreScore(niveau: PasswordTools.calculerNiveau(_motDePasse.text)),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _enCours ? null : _enregistrer,
          icon: const Icon(Icons.save),
          label: const Text('Vérifier et enregistrer'),
        ),
      ],
    );
  }

  /// Choisit quoi afficher comme résultat selon l'état
  Widget _buildResultat() {
    if (_enCours) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_erreur != null) {
      return CarteResultat(
        icone: Icons.error_outline,
        couleur: Colors.grey,
        titre: 'Compte non enregistré',
        message: _erreur!,
      );
    }
    final resultat = _resultat;
    if (resultat == null) return const SizedBox.shrink();
    if (resultat.fuites == 0) {
      return CarteResultat(
        icone: Icons.verified_user,
        couleur: Colors.green,
        titre: '${resultat.service} enregistré',
        message: "Ce mot de passe n'apparaît dans aucune fuite connue.",
      );
    }
    return CarteResultat(
      icone: Icons.warning_amber,
      couleur: Colors.red,
      titre: '${resultat.service} enregistré avec un avertissement',
      message: 'Ce mot de passe a été vu ${resultat.fuites} fois dans des '
          'fuites de données. Changez-le dès que possible !',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un compte')),
      body: LayoutBuilder(
        builder: (context, contraintes) {
          final deuxColonnes = contraintes.maxWidth >= _largeurDeuxColonnes;
          return ContenuDefilant(
            largeurMax: deuxColonnes ? 1000 : 700,
            child: deuxColonnes
            // Grand écran : formulaire à gauche, résultat à droite
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildFormulaire()),
                const SizedBox(width: 24),
                Expanded(child: _buildResultat()),
              ],
            )
            // Téléphone : tout sur une colonne
                : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildFormulaire(),
                const SizedBox(height: 24),
                _buildResultat(),
              ],
            ),
          );
        },
      ),
    );
  }
}