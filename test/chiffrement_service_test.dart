import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:cybercheck/services/chiffrement_service.dart';

void main() {
  late ChiffrementService service;

  // Une nouvelle clé aléatoire avant chaque test
  setUp(() async {
    service = await ChiffrementService.avecCleAleatoire();
  });

  group('ChiffrementService (AES-256-GCM)', () {
    test('déchiffrer redonne exactement le mot de passe d\'origine', () async {
      final chiffre = await service.chiffrer('Netflix2026!');
      expect(await service.dechiffrer(chiffre), 'Netflix2026!');
    });

    test('le texte chiffré ne contient pas le mot de passe en clair', () async {
      final chiffre = await service.chiffrer('Netflix2026!');
      expect(chiffre.contains('Netflix2026!'), false);
      final octets = utf8.decode(base64Decode(chiffre), allowMalformed: true);
      expect(octets.contains('Netflix2026!'), false);
    });

    test('deux chiffrements du même mot de passe sont différents (nonce)',
            () async {
          final a = await service.chiffrer('Netflix2026!');
          final b = await service.chiffrer('Netflix2026!');
          expect(a == b, false);
        });

    test('une autre clé ne peut pas déchiffrer', () async {
      final chiffre = await service.chiffrer('Netflix2026!');
      final autre = await ChiffrementService.avecCleAleatoire();
      await expectLater(autre.dechiffrer(chiffre), throwsA(anything));
    });

    test('une modification des données chiffrées est détectée', () async {
      final octets = base64Decode(await service.chiffrer('Netflix2026!'));
      octets[octets.length - 1] ^= 1; // on modifie un seul bit
      await expectLater(
          service.dechiffrer(base64Encode(octets)), throwsA(anything));
    });
  });
}