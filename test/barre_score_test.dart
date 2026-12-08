import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cybercheck/services/password_tools.dart';
import 'package:cybercheck/widgets/barre_score.dart';

void main() {
  // Tests des couleurs et textes partagés avec l'historique
  group('BarreScore (couleurs et textes)', () {
    test('chaque niveau a la bonne couleur', () {
      expect(BarreScore.couleurDe(NiveauScore.faible), Colors.red);
      expect(BarreScore.couleurDe(NiveauScore.moyen), Colors.orange);
      expect(BarreScore.couleurDe(NiveauScore.fort), Colors.green);
    });

    test('chaque niveau a le bon texte', () {
      expect(BarreScore.texteDe(NiveauScore.faible), 'Faible');
      expect(BarreScore.texteDe(NiveauScore.moyen), 'Moyen');
      expect(BarreScore.texteDe(NiveauScore.fort), 'Fort');
    });
  });

  // Test de widget : on affiche la barre dans un écran virtuel
  testWidgets('affiche le texte du niveau à l\'écran', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BarreScore(niveau: NiveauScore.fort)),
    ));
    expect(find.text('Robustesse : Fort'), findsOneWidget);
  });
}