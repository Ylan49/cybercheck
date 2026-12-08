import 'package:flutter/material.dart';
import '../widgets/bandeau_hors_ligne.dart';
import 'ajouter_compte_screen.dart';
import 'compte_screen.dart';
import 'generer_screen.dart';
import 'mes_comptes_screen.dart';

/// Écran principal avec navigation adaptative :
/// - téléphone : barre de navigation en bas ;
/// - tablette / PC : barre de navigation sur le côté gauche.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  int _index = 0; // onglet sélectionné

  /// Largeur à partir de laquelle on considère un grand écran
  static const _largeurGrandEcran = 700.0;

  // Les 4 écrans, dans l'ordre des onglets
  static const _ecrans = [
    AjouterCompteScreen(),
    MesComptesScreen(),
    GenererScreen(),
    CompteScreen(),
  ];

  // Les onglets, décrits une seule fois et utilisés par
  // les deux types de navigation (pas de copier-coller)
  static const _onglets = [
    (icone: Icons.add_circle_outline, iconeActive: Icons.add_circle, label: 'Ajouter'),
    (icone: Icons.lock_outline, iconeActive: Icons.lock, label: 'Mes comptes'),
    (icone: Icons.password, iconeActive: Icons.password, label: 'Générer'),
    (icone: Icons.person_outline, iconeActive: Icons.person, label: 'Compte'),
  ];

  void _changerOnglet(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    // IndexedStack garde chaque écran en mémoire
    final contenu = IndexedStack(index: _index, children: _ecrans);

    // LayoutBuilder donne la largeur disponible
    return LayoutBuilder(
      builder: (context, contraintes) {
        if (contraintes.maxWidth >= _largeurGrandEcran) {
          return _buildGrandEcran(context, contenu);
        }
        return _buildTelephone(contenu);
      },
    );
  }

  /// Téléphone : navigation en bas, bandeau hors ligne juste au-dessus
  Widget _buildTelephone(Widget contenu) {
    return Scaffold(
      body: contenu,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BandeauHorsLigne(),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _changerOnglet,
            destinations: [
              for (final o in _onglets)
                NavigationDestination(
                  icon: Icon(o.icone),
                  selectedIcon: Icon(o.iconeActive),
                  label: o.label,
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Tablette / PC : navigation sur le côté, bandeau hors ligne en haut
  Widget _buildGrandEcran(BuildContext context, Widget contenu) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: _changerOnglet,
            labelType: NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Icon(Icons.shield,
                  size: 40, color: Theme.of(context).colorScheme.primary),
            ),
            destinations: [
              for (final o in _onglets)
                NavigationRailDestination(
                  icon: Icon(o.icone),
                  selectedIcon: Icon(o.iconeActive),
                  label: Text(o.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                const BandeauHorsLigne(),
                Expanded(child: contenu),
              ],
            ),
          ),
        ],
      ),
    );
  }
}