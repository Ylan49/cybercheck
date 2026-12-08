import 'package:flutter/material.dart';
import '../models/compte_enregistre.dart';
import '../services/chiffrement_service.dart';
import '../services/presse_papiers.dart';
import '../storage/hive_storage.dart';
import '../widgets/carte_resultat.dart';

/// Écran « Mes comptes » : la liste du coffre, stockée dans Hive.
/// Fonctionne hors connexion. Les mots de passe ne sont jamais affichés :
/// on peut seulement les copier.
class MesComptesScreen extends StatelessWidget {
  const MesComptesScreen({super.key});

  /// Demande une confirmation avant une suppression
  Future<bool> _confirmer(
      BuildContext context, String titre, String message) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titre),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    return confirme == true;
  }

  /// Déchiffre le mot de passe et le copie (effacé après 30 secondes)
  Future<void> _copierMotDePasse(
      BuildContext context, CompteEnregistre compte) async {
    final motDePasse =
    await ChiffrementService.instance.dechiffrer(compte.motDePasseChiffre);
    if (!context.mounted) return;
    await PressePapiers.copier(context, motDePasse,
        message: 'Mot de passe copié', sensible: true);
  }

  /// Ouvre le panneau d'un compte : copier l'identifiant,
  /// copier le mot de passe, ou supprimer le compte
  void _ouvrirCompte(BuildContext context, CompteEnregistre compte) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (feuille) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(compte.service,
                  style: Theme.of(context).textTheme.titleLarge),
              Text(compte.identifiant,
                  style: const TextStyle(color: Colors.grey)),
              if (compte.estCompromis) ...[
                const SizedBox(height: 12),
                CarteResultat(
                  icone: Icons.warning_amber,
                  couleur: Colors.red,
                  titre: 'Mot de passe compromis',
                  message: 'Vu ${compte.fuites} fois dans des fuites. '
                      'Changez-le sur ${compte.service}.',
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.pop(feuille); // on ferme pour voir la confirmation
                  PressePapiers.copier(context, compte.identifiant,
                      message: 'Identifiant copié');
                },
                icon: const Icon(Icons.copy),
                label: const Text("Copier l'identifiant"),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(feuille);
                  _copierMotDePasse(context, compte);
                },
                icon: const Icon(Icons.key),
                label: const Text('Copier le mot de passe'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () async {
                  final ok = await _confirmer(
                    feuille,
                    'Supprimer ${compte.service} ?',
                    'Ce compte sera retiré du coffre.',
                  );
                  if (!ok) return;
                  await HiveStorage.supprimer(compte.id);
                  if (feuille.mounted) Navigator.pop(feuille);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Supprimer ce compte'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes comptes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Tout effacer',
            onPressed: () async {
              final ok = await _confirmer(context, 'Vider le coffre ?',
                  'Tous les comptes enregistrés seront supprimés.');
              if (ok) await HiveStorage.toutEffacer();
            },
          ),
        ],
      ),
      // Se redessine automatiquement dès que Hive change
      body: ValueListenableBuilder(
        valueListenable: HiveStorage.ecouter(),
        builder: (context, _, __) {
          final comptes = HiveStorage.lire();

          if (comptes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Aucun compte enregistré'),
                ],
              ),
            );
          }

          final compromis = comptes.where((c) => c.estCompromis).length;
          return Column(
            children: [
              // Résumé en haut de la liste
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '${comptes.length} compte(s) · $compromis compromis',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: compromis > 0 ? Colors.red : Colors.green,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: comptes.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final c = comptes[i];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(c.service.isEmpty
                            ? '?'
                            : c.service[0].toUpperCase()),
                      ),
                      title: Text(c.service),
                      subtitle: Text(c.identifiant),
                      trailing: Icon(
                        c.estCompromis
                            ? Icons.warning_amber
                            : Icons.verified_user,
                        color: c.estCompromis ? Colors.red : Colors.green,
                      ),
                      onTap: () => _ouvrirCompte(context, c),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}