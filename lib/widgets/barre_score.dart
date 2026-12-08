import 'package:flutter/material.dart';
import '../services/password_tools.dart';

/// Barre colorée qui affiche le niveau de robustesse.
/// Ses couleurs et textes sont aussi utilisés par l'historique.
class BarreScore extends StatelessWidget {
  final NiveauScore niveau;

  const BarreScore({super.key, required this.niveau});

  /// Couleur associée à un niveau (réutilisable partout)
  static Color couleurDe(NiveauScore niveau) => switch (niveau) {
    NiveauScore.faible => Colors.red,
    NiveauScore.moyen => Colors.orange,
    NiveauScore.fort => Colors.green,
  };

  /// Texte associé à un niveau (réutilisable partout)
  static String texteDe(NiveauScore niveau) => switch (niveau) {
    NiveauScore.faible => 'Faible',
    NiveauScore.moyen => 'Moyen',
    NiveauScore.fort => 'Fort',
  };

  // Remplissage de la barre selon le niveau
  double get _valeur => switch (niveau) {
    NiveauScore.faible => 0.33,
    NiveauScore.moyen => 0.66,
    NiveauScore.fort => 1.0,
  };

  @override
  Widget build(BuildContext context) {
    final couleur = couleurDe(niveau);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Robustesse : ${texteDe(niveau)}',
          style: TextStyle(fontWeight: FontWeight.bold, color: couleur),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: _valeur,
            minHeight: 10,
            color: couleur,
            backgroundColor: couleur.withAlpha(50),
          ),
        ),
      ],
    );
  }
}