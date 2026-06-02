import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/app_theme.dart';
import 'router/app_router.dart';
import 'services/notification_service.dart';
import 'firebase_options.dart'; // Contient les clés générées par FlutterFire CLI

Future<void> main() async {
  // securise le démarrage des composants Flutter
  WidgetsFlutterBinding.ensureInitialized();

  //Connecte l'app au serveur Firebase
  await Firebase.initializeApp( //Assure d'avoir configuré Firebase+généré firebase_options
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // bloque l'orientation de l'app en mode portrait (vertical) interdit de tourner l'écran
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Rend la barre d'état (batterie, heure) transparente avec icônes blanches
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  //Allume le système de notifications push en arrière-plan
  await NotificationService.instance.initialize();

// Démarre l'UI et crée le "réservoir de mémoire" (ProviderScope)
  runApp(const ProviderScope(child: chatnotesApp()));
}

//ConsumerWidget=Widget capable de lire les Providers Riverpod
class chatnotesApp extends ConsumerWidget {
  const chatnotesApp({super.key});

  @override //Construit l'interface de l'app
  Widget build(BuildContext context, WidgetRef ref) {

  //Surveille le routeur pour savoir quel écran afficher
    final router = ref.watch(appRouterProvider);

    //Configure l'app (Thème visuel et navigation)
    return MaterialApp.router( //materialapp c'est la base de toute app Flutter
      title: 'chatnotes',
      theme: AppTheme.light,
      routerConfig: router, //donne les règles de chaque navigation
      debugShowCheckedModeBanner: false,// Enlève le bandeau "DEBUG" en haut droite
    );
  }
}