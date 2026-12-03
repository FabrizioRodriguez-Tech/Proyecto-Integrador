import 'package:flutter/material.dart';
import 'theme/gstore_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'firebase_options.dart';
//Supabase Auth para el inicio de sesión con GitLab
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import 'secrets.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  // Encender el puente nativo antes de usar Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase usando las credenciales de firebase_options.dart
  await Firebase.initializeApp(options: firebaseOptions);

  //Correos de Firebase (recuperar contraseña) en español
  await FirebaseAuth.instance.setLanguageCode('es');

  //Supabase: además de las imágenes, maneja el inicio de sesión con GitLab
  await supa.Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'G-Store',
      //Toda la app en español (botones, menús y textos de Flutter)
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      //Tema gamer oscuro con acentos neón
      theme: gStoreTheme(),
      home: const LoginScreen(),
    );
  }
}