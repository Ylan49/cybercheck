import 'package:flutter_test/flutter_test.dart';
import 'package:cybercheck/models/compte_enregistre.dart';

void main() {
  final compte = CompteEnregistre(
    id: '1',
    service: 'Netflix',
    identifiant: 'ylan@mail.fr',
    motDePasseChiffre: 'QUJDMTIz',
    fuites: 3,
    date: DateTime(2026, 11, 4, 10, 0),
  );

  group('CompteEnregistre', () {
    test('toMap convertit correctement chaque champ', () {
      final map = compte.toMap();
      expect(map['service'], 'Netflix');
      expect(map['identifiant'], 'ylan@mail.fr');
      expect(map['motDePasseChiffre'], 'QUJDMTIz');
      expect(map['fuites'], 3);
      expect(map['date'], compte.date.millisecondsSinceEpoch);
    });

    test('fromMap recrée exactement le même compte (aller-retour)', () {
      final copie = CompteEnregistre.fromMap(compte.toMap());
      expect(copie.id, compte.id);
      expect(copie.service, compte.service);
      expect(copie.identifiant, compte.identifiant);
      expect(copie.motDePasseChiffre, compte.motDePasseChiffre);
      expect(copie.fuites, compte.fuites);
      expect(copie.date, compte.date);
    });

    test('un compte avec des fuites est compromis, sans fuite il ne l\'est pas',
            () {
          expect(compte.estCompromis, true);
          final sur = CompteEnregistre.fromMap({...compte.toMap(), 'fuites': 0});
          expect(sur.estCompromis, false);
        });

    test('ne stocke jamais de mot de passe en clair (sécurité)', () {
      // Seule la version chiffrée du mot de passe fait partie des champs
      expect(compte.toMap().keys.toSet(), {
        'id',
        'service',
        'identifiant',
        'motDePasseChiffre',
        'fuites',
        'date',
      });
    });
  });
}