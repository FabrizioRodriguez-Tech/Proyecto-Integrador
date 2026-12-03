import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../firebase_options.dart';
//GitLab se autentica con Supabase Auth (prefijo supa para no chocar con Firebase)
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import '../secrets.dart';
import '../screens/login_screen.dart';

//H2.C Lógica de autenticación compartida: Google Sign-In y cerrar sesión
class AuthService {
  static bool _googleReady = false;

  //google_sign_in 7.x: initialize() se llama una sola vez
  static Future<void> _initGoogle() async {
    if (_googleReady) return;
    //Web client ID de Firebase (está en firebase_options.dart, fuera de GitHub)
    final clientId =
        googleServerClientId.startsWith('PEGAR') ? null : googleServerClientId;
    await GoogleSignIn.instance.initialize(serverClientId: clientId);
    _googleReady = true;
  }

  //1) Google muestra la cuenta  2) obtenemos el idToken  3) Firebase inicia sesión
  static Future<UserCredential> signInWithGoogle() async {
    await _initGoogle();
    final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();
    final String? idToken = account.authentication.idToken;
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  //Dirección a la que GitLab regresa al terminar (deep link del AndroidManifest)
  static const String gitlabRedirect = 'io.supabase.gstore://login-callback';

  //GitLab por Supabase: abre el navegador para iniciar sesión en GitLab.
  //Al terminar, GitLab regresa a la app por el deep link y Supabase guarda la sesión.
  static Future<void> signInWithGitLab() async {
    if (supabaseAnonKey.startsWith('PEGAR')) {
      throw Exception('Falta la llave anon de Supabase en lib/secrets.dart');
    }
    final launched = await supa.Supabase.instance.client.auth.signInWithOAuth(
      supa.OAuthProvider.gitlab,
      redirectTo: gitlabRedirect,
      authScreenLaunchMode: supa.LaunchMode.externalApplication,
    );
    if (!launched) throw Exception('No se pudo abrir el navegador');
  }

  //Usuario que entró con GitLab (null si entró por Firebase)
  static supa.User? get gitlabUser => supa.Supabase.instance.client.auth.currentUser;

  //Avisa cuando Supabase inicia o cierra sesión
  static Stream<supa.AuthState> get supabaseAuthChanges =>
      supa.Supabase.instance.client.auth.onAuthStateChange;

  //Cierra sesión en Google (si aplica) y en Firebase, y vuelve al Login
  static Future<void> signOut(BuildContext context) async {
    try {
      await _initGoogle();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      //Si el usuario entró con correo, no pasa nada
    }
    try {
      //Si entró con GitLab, cerramos también la sesión de Supabase
      if (gitlabUser != null) await supa.Supabase.instance.client.auth.signOut();
    } catch (_) {}
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }
}
