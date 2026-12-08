import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Chiffre et déchiffre les mots de passe du coffre avec AES-256-GCM.
/// La clé est générée aléatoirement sur chaque appareil et rangée dans le
/// stockage sécurisé du système (Android Keystore, Trousseau iOS) :
/// elle n'est jamais écrite dans le code ni dans un fichier de l'appli.
class ChiffrementService {
  static final _algorithme = AesGcm.with256bits();
  static const _nomCle = 'cle_coffre';

  /// Instance utilisée par toute l'appli (créée au démarrage dans main)
  static late ChiffrementService instance;

  final SecretKey _cle;

  ChiffrementService(this._cle);

  /// Récupère la clé dans le stockage sécurisé,
  /// ou la crée au tout premier lancement de l'appli
  static Future<ChiffrementService> initialiser() async {
    const stockage = FlutterSecureStorage();
    final cleEnregistree = await stockage.read(key: _nomCle);
    if (cleEnregistree != null) {
      return ChiffrementService(SecretKey(base64Decode(cleEnregistree)));
    }
    final nouvelleCle = await _algorithme.newSecretKey();
    await stockage.write(
      key: _nomCle,
      value: base64Encode(await nouvelleCle.extractBytes()),
    );
    return ChiffrementService(nouvelleCle);
  }

  /// Crée un service avec une clé aléatoire non enregistrée (pour les tests)
  static Future<ChiffrementService> avecCleAleatoire() async =>
      ChiffrementService(await _algorithme.newSecretKey());

  /// Chiffre un texte. Le résultat (en base64) contient, à la suite :
  /// le nonce (12 octets, différent à chaque fois), le texte chiffré
  /// et le code d'authentification (16 octets) qui détecte toute modification.
  Future<String> chiffrer(String texteClair) async {
    final boite = await _algorithme.encrypt(
      utf8.encode(texteClair),
      secretKey: _cle,
    );
    return base64Encode(boite.concatenation());
  }

  /// Déchiffre un texte. Échoue si la clé est mauvaise
  /// ou si les données chiffrées ont été modifiées.
  Future<String> dechiffrer(String texteChiffre) async {
    final boite = SecretBox.fromConcatenation(
      base64Decode(texteChiffre),
      nonceLength: _algorithme.nonceLength,
      macLength: _algorithme.macAlgorithm.macLength,
    );
    final octets = await _algorithme.decrypt(boite, secretKey: _cle);
    return utf8.decode(octets);
  }
}