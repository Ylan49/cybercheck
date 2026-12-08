import 'dart:math';

/// Les trois niveaux de robustesse possibles
enum NiveauScore { faible, moyen, fort }

/// Outils qui fonctionnent en local, sans Internet :
/// calcul de la robustesse et génération de mots de passe.
class PasswordTools {
  // Les familles de caractères disponibles
  static const _minuscules = 'abcdefghijklmnopqrstuvwxyz';
  static const _majuscules = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _chiffres = '0123456789';
  static const _symboles = '!@#\$%&*()-_=+[]{};:,.?';

  /// Compte les points de robustesse (de 0 à 4) :
  /// +1 si 12 caractères ou plus, +1 majuscule, +1 chiffre, +1 symbole.
  static int calculerPoints(String motDePasse) {
    int points = 0;
    if (motDePasse.length >= 12) points++;
    if (motDePasse.contains(RegExp(r'[A-Z]'))) points++;
    if (motDePasse.contains(RegExp(r'[0-9]'))) points++;
    if (motDePasse.contains(RegExp(r'[^a-zA-Z0-9]'))) points++;
    return points;
  }

  /// Transforme les points en niveau.
  /// Un mot de passe de moins de 8 caractères est toujours faible.
  static NiveauScore calculerNiveau(String motDePasse) {
    if (motDePasse.length < 8) return NiveauScore.faible;
    final points = calculerPoints(motDePasse);
    if (points <= 1) return NiveauScore.faible;
    if (points <= 3) return NiveauScore.moyen;
    return NiveauScore.fort;
  }

  /// Génère un mot de passe aléatoire avec Random.secure(),
  /// le générateur aléatoire sécurisé de Dart.
  /// Les minuscules sont toujours incluses, le reste est optionnel.
  static String generer({
    int longueur = 16,
    bool majuscules = true,
    bool chiffres = true,
    bool symboles = true,
  }) {
    final random = Random.secure();
    final longueurFinale = max(longueur, 8); // 8 caractères minimum

    // 1. Les familles choisies par l'utilisateur
    final familles = <String>[_minuscules];
    if (majuscules) familles.add(_majuscules);
    if (chiffres) familles.add(_chiffres);
    if (symboles) familles.add(_symboles);

    // 2. Un caractère de chaque famille choisie, pour être sûr
    //    qu'elle est bien présente dans le résultat
    final caracteres = familles
        .map((famille) => famille[random.nextInt(famille.length)])
        .toList();

    // 3. On complète avec des caractères pris dans toutes les familles
    final tous = familles.join();
    while (caracteres.length < longueurFinale) {
      caracteres.add(tous[random.nextInt(tous.length)]);
    }

    // 4. On mélange, pour que les caractères garantis ne soient pas
    //    toujours au début
    caracteres.shuffle(random);
    return caracteres.join();
  }
}