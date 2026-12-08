import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

/// Bandeau orange affiché quand l'appareil n'a plus de réseau.
/// Il apparaît et disparaît tout seul.
class BandeauHorsLigne extends StatefulWidget {
  const BandeauHorsLigne({super.key});

  @override
  State<BandeauHorsLigne> createState() => _BandeauHorsLigneState();
}

class _BandeauHorsLigneState extends State<BandeauHorsLigne> {
  bool _horsLigne = false;
  StreamSubscription<List<ConnectivityResult>>? _abonnement;

  @override
  void initState() {
    super.initState();
    // État du réseau au démarrage
    Connectivity().checkConnectivity().then(_mettreAJour);
    // Puis écoute de chaque changement (Wi-Fi coupé, 4G retrouvée…)
    _abonnement = Connectivity().onConnectivityChanged.listen(_mettreAJour);
  }

  /// Hors ligne = aucune connexion disponible
  void _mettreAJour(List<ConnectivityResult> resultats) {
    if (!mounted) return;
    setState(() {
      _horsLigne = resultats.every((r) => r == ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _abonnement?.cancel(); // on arrête d'écouter (économie d'énergie)
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_horsLigne) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: Colors.orange,
      padding: const EdgeInsets.all(8),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, color: Colors.white),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'Mode hors ligne : vérification des fuites indisponible',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}