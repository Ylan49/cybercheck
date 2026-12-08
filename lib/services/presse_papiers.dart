import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copie un texte dans le presse-papiers et affiche une confirmation.
/// Pour une donnée sensible (mot de passe), le presse-papiers est vidé
/// automatiquement après 30 secondes, pour que d'autres applis ne puissent
/// pas le lire plus tard.
class PressePapiers {
  static const delaiEffacement = Duration(seconds: 30);

  static Future<void> copier(
      BuildContext context,
      String texte, {
        required String message,
        bool sensible = false,
      }) async {
    await Clipboard.setData(ClipboardData(text: texte));

    if (sensible) {
      Timer(delaiEffacement, () async {
        // On n'efface que si l'utilisateur n'a rien copié d'autre entre-temps
        final contenu = await Clipboard.getData(Clipboard.kTextPlain);
        if (contenu?.text == texte) {
          await Clipboard.setData(const ClipboardData(text: ''));
        }
      });
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(sensible ? '$message (effacé dans 30 s)' : message),
    ));
  }
}