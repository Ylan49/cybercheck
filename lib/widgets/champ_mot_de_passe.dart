import 'package:flutter/material.dart';

/// Champ de saisie de mot de passe avec l'icône d'œil
/// pour afficher ou masquer le texte.
/// Réutilisé par l'écran Ajouter un compte et l'écran Connexion.
class ChampMotDePasse extends StatefulWidget {
  final TextEditingController controleur;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool avecIconeCadenas;

  /// Indices pour le remplissage automatique du système.
  /// Null par défaut : le système ne propose rien pour ce champ
  /// (c'est le cas dans l'écran Ajouter un compte).
  final Iterable<String>? autofillHints;

  const ChampMotDePasse({
    super.key,
    required this.controleur,
    this.onChanged,
    this.onSubmitted,
    this.avecIconeCadenas = false,
    this.autofillHints,
  });

  @override
  State<ChampMotDePasse> createState() => _ChampMotDePasseState();
}

class _ChampMotDePasseState extends State<ChampMotDePasse> {
  bool _masque = true; // texte caché par des points

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controleur,
      obscureText: _masque,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      autofillHints: widget.autofillHints,
      decoration: InputDecoration(
        labelText: 'Mot de passe',
        border: const OutlineInputBorder(),
        prefixIcon:
        widget.avecIconeCadenas ? const Icon(Icons.lock_outline) : null,
        suffixIcon: IconButton(
          icon: Icon(_masque ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _masque = !_masque),
        ),
      ),
    );
  }
}