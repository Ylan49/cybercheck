import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/contenu_defilant.dart';

/// Écran Compte : email de l'utilisateur et bouton de déconnexion.
class CompteScreen extends StatelessWidget {
  const CompteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return Scaffold(
      appBar: AppBar(title: const Text('Mon compte')),
      body: ContenuDefilant(
        largeurMax: 500,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.account_circle, size: 80, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              auth.utilisateur?.email ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            const Card(
              child: ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('Vos mots de passe sont chiffrés (AES-256)'),
                subtitle: Text('Ils restent sur cet appareil, chiffrés avec '
                    'une clé rangée dans le stockage sécurisé du système. '
                    'Ils ne sont jamais affichés ni envoyés sur Internet.'),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: () => auth.deconnecter(),
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}