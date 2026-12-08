import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/compte_enregistre.dart';

/// Gère le coffre des comptes, stocké sur l'appareil avec Hive.
/// Fonctionne sans Internet. Les mots de passe y sont stockés chiffrés.
class HiveStorage {
  static const _nomBoite = 'comptes';

  /// À appeler une seule fois au démarrage de l'appli
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_nomBoite);
  }

  // La "boîte" Hive qui contient les comptes (clé = identifiant du compte)
  static Box get _boite => Hive.box(_nomBoite);

  /// Enregistre un compte
  static Future<void> ajouter(CompteEnregistre compte) async {
    await _boite.put(compte.id, compte.toMap());
  }

  /// Renvoie tous les comptes, triés par nom de service
  static List<CompteEnregistre> lire() {
    final comptes = _boite.values
        .map((m) => CompteEnregistre.fromMap(m as Map))
        .toList();
    comptes.sort((a, b) =>
        a.service.toLowerCase().compareTo(b.service.toLowerCase()));
    return comptes;
  }

  /// Supprime un compte
  static Future<void> supprimer(String id) async {
    await _boite.delete(id);
  }

  /// Vide tout le coffre
  static Future<void> toutEffacer() async {
    await _boite.clear();
  }

  /// Permet à un écran de se mettre à jour dès que le coffre change
  static ValueListenable<Box> ecouter() => _boite.listenable();
}