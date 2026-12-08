import 'package:flutter_test/flutter_test.dart';
import 'package:cybercheck/services/password_tools.dart';

void main() {
  // Tests du calcul de robustesse
  group('calculerNiveau', () {
    test('un mot de passe trop court est faible', () {
      expect(PasswordTools.calculerNiveau('A1!'), NiveauScore.faible);
    });

    test('que des minuscules, même long, est faible', () {
      expect(PasswordTools.calculerNiveau('abcdefghijklmnop'),
          NiveauScore.faible);
    });

    test('majuscule + chiffre donne moyen', () {
      expect(PasswordTools.calculerNiveau('Password1'), NiveauScore.moyen);
    });

    test('long + majuscule + chiffre + symbole donne fort', () {
      expect(PasswordTools.calculerNiveau('Zq9!vLm#28xPw4'), NiveauScore.fort);
    });
  });

  // Tests du générateur
  group('generer', () {
    test('respecte la longueur demandée', () {
      expect(PasswordTools.generer(longueur: 16).length, 16);
    });

    test('impose 8 caractères minimum', () {
      expect(PasswordTools.generer(longueur: 3).length, 8);
    });

    test('contient un chiffre si demandé', () {
      final mdp = PasswordTools.generer(chiffres: true);
      expect(mdp.contains(RegExp(r'[0-9]')), true);
    });

    test('ne contient aucun symbole si non demandé', () {
      final mdp = PasswordTools.generer(symboles: false);
      expect(mdp.contains(RegExp(r'[^a-zA-Z0-9]')), false);
    });

    test('deux mots de passe générés sont différents', () {
      expect(PasswordTools.generer() == PasswordTools.generer(), false);
    });

    test('un mot de passe généré avec toutes les options est fort', () {
      final mdp = PasswordTools.generer(longueur: 16);
      expect(PasswordTools.calculerNiveau(mdp), NiveauScore.fort);
    });
  });
}