import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Interroge l'API Pwned Passwords avec le k-anonymat :
/// le mot de passe n'est jamais envoyé sur Internet.
class PwnedService {
  /// Calcule l'empreinte SHA-1 du mot de passe (en majuscules) et la découpe :
  /// - prefixe : les 5 premiers caractères, envoyés à l'API ;
  /// - suffixe : les 35 suivants, gardés sur l'appareil.
  static ({String prefixe, String suffixe}) decouperEmpreinte(
      String motDePasse) {
    final hash =
    sha1.convert(utf8.encode(motDePasse)).toString().toUpperCase();
    return (prefixe: hash.substring(0, 5), suffixe: hash.substring(5));
  }

  /// Cherche le suffixe dans la réponse de l'API,
  /// composée de lignes "SUFFIXE:NOMBRE".
  /// Renvoie le nombre de fuites, ou 0 si le suffixe est absent.
  static int chercherDansReponse(String corps, String suffixe) {
    for (final ligne in const LineSplitter().convert(corps)) {
      final morceaux = ligne.split(':');
      if (morceaux.length == 2 && morceaux[0].trim() == suffixe) {
        return int.parse(morceaux[1].trim());
      }
    }
    return 0;
  }

  /// Renvoie le nombre de fois où le mot de passe a été vu dans des fuites
  /// (0 = jamais vu).
  Future<int> nombreDeFuites(String motDePasse) async {
    final empreinte = decouperEmpreinte(motDePasse);

    // Seul le préfixe part sur Internet
    final reponse = await http.get(
      Uri.https('api.pwnedpasswords.com', '/range/${empreinte.prefixe}'),
    );
    if (reponse.statusCode != 200) {
      throw Exception('Erreur API : ${reponse.statusCode}');
    }

    // La comparaison se fait en local, sur l'appareil
    return chercherDansReponse(reponse.body, empreinte.suffixe);
  }
}