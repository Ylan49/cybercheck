/// Un compte enregistré dans le coffre (Netflix, Free…).
/// Le mot de passe n'est JAMAIS stocké en clair :
/// seulement sa version chiffrée avec AES-256-GCM.
class CompteEnregistre {
  final String id;
  final String service;
  final String identifiant;
  final String motDePasseChiffre;
  final int fuites; // nombre de fois vu dans des fuites (0 = jamais)
  final DateTime date;

  const CompteEnregistre({
    required this.id,
    required this.service,
    required this.identifiant,
    required this.motDePasseChiffre,
    required this.fuites,
    required this.date,
  });

  /// Le mot de passe a-t-il déjà fuité ?
  bool get estCompromis => fuites > 0;

  /// Transforme le compte en dictionnaire pour le stocker dans Hive
  Map<String, dynamic> toMap() => {
    'id': id,
    'service': service,
    'identifiant': identifiant,
    'motDePasseChiffre': motDePasseChiffre,
    'fuites': fuites,
    'date': date.millisecondsSinceEpoch,
  };

  /// Recrée un compte à partir d'un dictionnaire lu dans Hive
  factory CompteEnregistre.fromMap(Map map) => CompteEnregistre(
    id: map['id'] as String,
    service: map['service'] as String,
    identifiant: map['identifiant'] as String,
    motDePasseChiffre: map['motDePasseChiffre'] as String,
    fuites: map['fuites'] as int,
    date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
  );
}