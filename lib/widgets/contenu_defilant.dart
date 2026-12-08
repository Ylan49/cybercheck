import 'package:flutter/material.dart';

/// Contenu qui défile verticalement et reste centré avec une largeur
/// maximale : sur un grand écran (PC, tablette), il ne s'étire pas
/// sur toute la largeur. Réutilisé par plusieurs écrans.
class ContenuDefilant extends StatelessWidget {
  final Widget child;
  final double largeurMax;

  const ContenuDefilant({
    super.key,
    required this.child,
    this.largeurMax = 700,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: largeurMax),
          child: child,
        ),
      ),
    );
  }
}