import 'package:flutter/material.dart';

/// Carte qui affiche un résultat : une icône colorée, un titre et un message.
/// Réutilisée pour tous les cas (compromis, sûr, erreur).
class CarteResultat extends StatelessWidget {
  final IconData icone;
  final Color couleur;
  final String titre;
  final String message;

  const CarteResultat({
    super.key,
    required this.icone,
    required this.couleur,
    required this.titre,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone, color: couleur, size: 36),
        title: Text(
          titre,
          style: TextStyle(fontWeight: FontWeight.bold, color: couleur),
        ),
        subtitle: Text(message),
      ),
    );
  }
}