import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../firebase_options.dart';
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

  //Cierra sesión en Google (si aplica) y en Firebase, y vuelve al Login
  static Future<void> signOut(BuildContext context) async {
    try {
      await _initGoogle();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      //Si el usuario entró con correo, no pasa nada
    }
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }
}
