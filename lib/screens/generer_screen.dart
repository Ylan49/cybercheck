import 'package:flutter/material.dart';
import '../services/password_tools.dart';
import '../services/presse_papiers.dart';
import '../widgets/barre_score.dart';
import '../widgets/contenu_defilant.dart';

/// Écran qui génère un mot de passe selon les options choisies.
class GenererScreen extends StatefulWidget {
  const GenererScreen({super.key});

  @override
  State<GenererScreen> createState() => _GenererScreenState();
}

class _GenererScreenState extends State<GenererScreen> {
  double _longueur = 16;
  bool _majuscules = true;
  bool _chiffres = true;
  bool _symboles = true;
  String _motDePasse = PasswordTools.generer(); // généré dès l'ouverture

  /// Génère un nouveau mot de passe avec les options actuelles
  void _generer() {
    setState(() {
      _motDePasse = PasswordTools.generer(
        longueur: _longueur.round(),
        majuscules: _majuscules,
        chiffres: _chiffres,
        symboles: _symboles,
      );
    });
  }

  /// Un interrupteur d'option (factorisé pour éviter le copier-coller).
  /// Chaque changement d'option régénère un mot de passe.
  Widget _option(String titre, bool valeur, void Function(bool) modifier) {
    return SwitchListTile(
      title: Text(titre),
      value: valeur,
      onChanged: (v) {
        modifier(v);
        _generer();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Générer un mot de passe')),
      body: ContenuDefilant(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Le mot de passe généré
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SelectableText(
                  _motDePasse,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontFamily: 'monospace'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            BarreScore(niveau: PasswordTools.calculerNiveau(_motDePasse)),
            const SizedBox(height: 20),

            // La longueur
            Text('Longueur : ${_longueur.round()} caractères'),
            Slider(
              value: _longueur,
              min: 8,
              max: 32,
              divisions: 24,
              label: '${_longueur.round()}',
              onChanged: (v) {
                _longueur = v;
                _generer();
              },
            ),

            // Les options
            _option('Majuscules (A-Z)', _majuscules, (v) => _majuscules = v),
            _option('Chiffres (0-9)', _chiffres, (v) => _chiffres = v),
            _option('Symboles (!@#…)', _symboles, (v) => _symboles = v),
            const SizedBox(height: 20),

            // Les boutons
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _generer,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Générer'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => PressePapiers.copier(
                      context,
                      _motDePasse,
                      message: 'Mot de passe copié',
                      sensible: true,
                    ),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copier'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}