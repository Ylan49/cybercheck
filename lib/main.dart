import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'screens/accueil_screen.dart';
import 'screens/connexion_screen.dart';
import 'services/auth_service.dart';
import 'services/chiffrement_service.dart';
import 'storage/hive_storage.dart';

Future<void> main() async {
  // Nécessaire avant d'utiliser Hive, la clé et Supabase dans main()
  WidgetsFlutterBinding.ensureInitialized();
  await HiveStorage.init();
  ChiffrementService.instance = await ChiffrementService.initialiser();
  await Supabase.initialize(
    url: Config.supabaseUrl,
    anonKey: Config.supabaseCle,
  );
  runApp(const CyberCheckApp());
}

/// Racine de l'application CyberCheck
class CyberCheckApp extends StatelessWidget {
  const CyberCheckApp({super.key});

  /// Crée un thème clair ou sombre à partir d'une seule couleur
  /// (pas de copier-coller entre les deux thèmes)
  static ThemeData _creerTheme(Brightness luminosite) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: luminosite,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CyberCheck',
      debugShowCheckedModeBanner: false,
      theme: _creerTheme(Brightness.light),
      darkTheme: _creerTheme(Brightness.dark),
      themeMode: ThemeMode.system, // suit le réglage de l'appareil
      home: const Portail(),
    );
  }
}

/// Affiche la connexion ou l'appli selon que l'utilisateur est connecté.
/// Se met à jour tout seul à chaque connexion / déconnexion.
class Portail extends StatelessWidget {
  const Portail({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return StreamBuilder<AuthState>(
      stream: auth.changements,
      builder: (context, _) => auth.utilisateur == null
          ? const ConnexionScreen()
          : const AccueilScreen(),
    );
  }
}