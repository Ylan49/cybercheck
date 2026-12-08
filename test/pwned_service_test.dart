import 'package:flutter_test/flutter_test.dart';
import 'package:cybercheck/services/pwned_service.dart';

void main() {
  // Tests du calcul et du découpage de l'empreinte SHA-1
  group('decouperEmpreinte', () {
    test("calcule la bonne empreinte SHA-1 de 'password'", () {
      // Empreinte SHA-1 officielle de "password"
      final e = PwnedService.decouperEmpreinte('password');
      expect(e.prefixe + e.suffixe,
          '5BAA61E4C9B93F3F0682250B6CF8331B7EE68FD8');
    });

    test('envoie 5 caractères et en garde 35 (k-anonymat)', () {
      final e = PwnedService.decouperEmpreinte('nimporte quoi');
      expect(e.prefixe.length, 5);
      expect(e.suffixe.length, 35);
    });

    test('le même mot de passe donne toujours la même empreinte', () {
      final a = PwnedService.decouperEmpreinte('Soleil123');
      final b = PwnedService.decouperEmpreinte('Soleil123');
      expect(a, b);
    });
  });

  // Tests de la lecture de la réponse de l'API (sans Internet)
  group('chercherDansReponse', () {
    // Une fausse réponse au format de l'API
    const reponse = '0018A45C4D1DEF81644B54AB7F969B88D65:1\r\n'
        '1E4C9B93F3F0682250B6CF8331B7EE68FD8:9545824\r\n'
        '011053FD0102E94D6AE2F8B83D76FAF94F6:7';

    test('trouve le nombre de fuites quand le suffixe est présent', () {
      expect(
        PwnedService.chercherDansReponse(
            reponse, '1E4C9B93F3F0682250B6CF8331B7EE68FD8'),
        9545824,
      );
    });

    test('renvoie 0 quand le suffixe est absent', () {
      expect(
        PwnedService.chercherDansReponse(
            reponse, 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'),
        0,
      );
    });

    test('renvoie 0 pour une réponse vide', () {
      expect(PwnedService.chercherDansReponse('', 'ABC'), 0);
    });
  });
}