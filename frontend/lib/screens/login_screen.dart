import 'package:flutter/material.dart';
import '../theme/gstore_theme.dart';
import 'package:rive/rive.dart';
import 'dart:async'; //3.1 Importar el timer
//5.1 Importar Firebase Auth y la pantalla de productos
import 'package:firebase_auth/firebase_auth.dart';
import 'products_screen.dart';
//H1.B Importar la pantalla de registro
import 'signup_screen.dart';
//H2.C Google Sign-In
import 'package:google_sign_in/google_sign_in.dart';
import '../services/auth_service.dart';
//GitLab (Supabase Auth)
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Control para mostrar/Ocultar contraseña
  bool _isObscure = true;

  // 1.1 Máquina estados / Cerebro de la animación
  StateMachineController? _controller;

  // StateMachineInputss ()
  SMIBool? _isChecking;
  SMIBool? _isHandsUp;
  SMITrigger? _trigSuccess;
  SMITrigger? _trigFail;
  SMINumber? _numLook;

  //3.2 Timer para detener el recorrido de la mirada
  Timer? _typingDebounce;
  

  //2.1 Crear Variables para FocusNode
  final _emailFocus = FocusNode();
  final _passwordFocus= FocusNode();

  //4.1 Controllers para manipular lo que escribe el usuario
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

   //5.2 Variable para mostrar el CircularProgressIndicator mientras carga
  bool _isLoading = false;
  //H2.C Loading del botón de Google
  bool _isGoogleLoading = false;
  //GitLab: loading del botón y bandera de "esperando regreso del navegador"
  bool _isGitLabLoading = false;
  bool _waitingGitLab = false;
  StreamSubscription<supa.AuthState>? _supabaseSub;

  //Hay algún inicio de sesión en curso (deshabilita los botones)
  bool get _busy => _isLoading || _isGoogleLoading || _isGitLabLoading;

  //H1.A Mensaje global único (OWASP): nunca decimos si falló el correo o la contraseña
  static const String _genericError =
      'Credenciales inválidas. Verifica tu correo y contraseña.';

  //H1.A Mostrar un mensaje global en un SnackBar
  void _showMessage(String message, {Color color = Colors.redAccent}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  //4.4 Dar acción al botón
  //5.3 Convertir _onLogin en asíncrono (Future<void> ... async)
  Future<void> _onLogin() async {
    //Recortar espacios en blanco accidentales
    final email = emailCtrl.text.trim();
    final pass = passCtrl.text;

    //4.6 Cerrar teclado y oso en forma neutral
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _isChecking?.change(false);
    _isHandsUp?.change(false);
    _numLook?.value = 50.0;

    //H1.A Solo validamos que los campos no estén vacíos (sin Regex en el Login)
    if (email.isEmpty || pass.isEmpty) {
      _trigFail?.fire();
      _showMessage('Ingresa tu correo y tu contraseña.');
      return;
    }

    //5.4 Activar el CircularProgressIndicator
    setState(() {
      _isLoading = true;
    });

    try {
      //5.5 Autenticar usuario en Firebase (esperamos un par de segundos para ver el loading)
      await Future.delayed(const Duration(seconds: 2));
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: pass,
      );

      //5.6 Apagar loading, disparar éxito del osito y esperar a que termine su animación
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      _trigSuccess?.fire();
      await Future.delayed(const Duration(seconds: 2));

      //5.7 Navegar a la pantalla de productos de Spring Boot
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProductsScreen()),
      );
    } catch (e) {
      //5.8 Si Firebase rechaza el login, apagar loading y mostrar al osito triste
      //H1.A Mismo mensaje genérico para cualquier error de Firebase
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      _trigFail?.fire();
      _showMessage(_genericError);
    }
  }

  //H2.C Iniciar sesión con Google: el osito celebra y vamos al catálogo
  Future<void> _onGoogleLogin() async {
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _isChecking?.change(false);
    _isHandsUp?.change(false);
    _numLook?.value = 50.0;

    setState(() => _isGoogleLoading = true);
    try {
      await AuthService.signInWithGoogle();
      if (!mounted) return;
      setState(() => _isGoogleLoading = false);
      _trigSuccess?.fire();
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProductsScreen()),
      );
    } on GoogleSignInException catch (e) {
      if (!mounted) return;
      setState(() => _isGoogleLoading = false);
      //Si el usuario cerró la ventana de Google, no es un error
      if (e.code == GoogleSignInExceptionCode.canceled) return;
      debugPrint('Google Sign-In: $e');
      _trigFail?.fire();
      _showMessage('No se pudo iniciar sesión con Google.');
    } catch (e) {
      debugPrint('Google Sign-In: $e');
      if (!mounted) return;
      setState(() => _isGoogleLoading = false);
      _trigFail?.fire();
      _showMessage('No se pudo iniciar sesión con Google.');
    }
  }

  //GitLab por Supabase: abre el navegador; el regreso se detecta en _supabaseSub
  Future<void> _onGitLabLogin() async {
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _isChecking?.change(false);
    _isHandsUp?.change(false);
    _numLook?.value = 50.0;

    setState(() => _isGitLabLoading = true);
    try {
      _waitingGitLab = true;
      await AuthService.signInWithGitLab();
    } catch (e) {
      debugPrint('GitLab: $e');
      _waitingGitLab = false;
      if (!mounted) return;
      _trigFail?.fire();
      _showMessage('No se pudo iniciar sesión con GitLab.');
    } finally {
      //El navegador ya se abrió: quitamos el loading del botón
      if (mounted) setState(() => _isGitLabLoading = false);
    }
  }

  //Cuando GitLab regresa a la app y Supabase confirma la sesión:
  //el osito celebra y vamos al catálogo
  Future<void> _onGitLabSignedIn() async {
    _waitingGitLab = false;
    if (!mounted) return;
    _trigSuccess?.fire();
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ProductsScreen()),
    );
  }

  //H1.C Recuperar contraseña con un Dialog
  Future<void> _showForgotPasswordDialog() async {
    final resetCtrl = TextEditingController(text: emailCtrl.text.trim());

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Recuperar contraseña'),
        content: TextField(
          controller: resetCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'Correo electrónico',
            prefixIcon: Icon(Icons.email),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final email = resetCtrl.text.trim();
              if (email.isEmpty) return;
              Navigator.pop(dialogContext);
              try {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
              } catch (_) {
                // Ignoramos el error a propósito: no revelamos si el correo existe
              }
              //Mensaje neutral (OWASP: evitar enumeración de cuentas)
              if (!mounted) return;
              _showMessage(
                'Si el correo está registrado, recibirás un enlace para restablecer tu contraseña.',
                color: Colors.green,
              );
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }

//2.2 Crear los oyentes (listener)
  @override
  void initState(){
    super.initState();
    //GitLab: escuchar cuando Supabase inicia sesión al volver del navegador
    _supabaseSub = AuthService.supabaseAuthChanges.listen((data) {
      if (data.event == supa.AuthChangeEvent.signedIn && _waitingGitLab) {
        _onGitLabSignedIn();
      }
    });
    _emailFocus.addListener(() {
      if (_emailFocus.hasFocus){
        if (_isHandsUp != null){
          _isHandsUp?.change(false);

        //3.3 Mirada neutral
        _numLook?.value=50.0; 
        }
      }
    });

    _passwordFocus.addListener(() {
      //Manos arriba en password
      _isHandsUp?.change(_passwordFocus.hasFocus);
    });
    
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                SizedBox(
                  width: screenSize.width,
                  height: 200,
                  child: RiveAnimation.asset(
                    'assets/login_bear.riv',
                    stateMachines: const ['Login Machine'],
                    // 1.2 Vincular la animación
                    onInit: (artboard) {
                      _controller = StateMachineController.fromArtboard(
                        artboard,
                        'Login Machine',
                      );

                      // 1.3 Verificar que inició bien
                      if (_controller == null) return;
                      artboard.addController(_controller!);

                      // 1.4 Vincular las variables
                      _isChecking = _controller!.findSMI('isChecking');
                      _isHandsUp = _controller!.findSMI('isHandsUp');
                      _trigSuccess = _controller!.findSMI('trigSuccess');
                      _trigFail = _controller!.findSMI('trigFail');
                      _numLook = _controller!.findSMI('numLook');
                    },
                  ),
                ),

                const SizedBox(height: 10),

                // Email
                TextField(
                  //4.8 Vincular el controller
                  controller: emailCtrl,
                  //2.3 Asignar el focus al textfield
                  focusNode: _emailFocus,
                  // 1.5 Vincular a campo de texto
                  onChanged: (value) {
                    if (_isHandsUp != null) {
                      // No tapes los ojos al ver el email
                      //_isHandsUp!.change(false);
                    }

                    if (_isChecking != null) {
                      //Activa modo chismoso
                      _isChecking!.change(true);
                      //3.4 Implementar recorrido con la mirada
                      //Ajuste de límites del 0 al 100
                      //80 medida de calibración. Clamp es un rango
                      final look = (value.length/80.0*100.0).clamp(
                        0.0,
                        100.0
                        );
                        _numLook?.value=look;

                        //3.5 Debounce: Si vuelve a teclear, reinicia el contador
                        _typingDebounce?.cancel();
                        //Crear el nuevo timer
                        _typingDebounce = Timer(const Duration(seconds: 3), (){
                          //Si se cierra la pantalla, termina la ejecución.
                          if (!mounted) return;
                          //Mirada neutra
                          _isChecking?.change(false);
                        });
                    }
                  },
                  decoration: InputDecoration(
                    hintText: "Correo electrónico",
                    prefixIcon: const Icon(Icons.email),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Contraseña
                TextField(
                  //4.8 Vincular el controller
                  controller: passCtrl,
                  //2.3 Asignar el focus al textfield
                  focusNode: _passwordFocus,
                  //1.5 Vincular a campo de texto
                  onChanged: (value) {
                    if (_isChecking != null) {
                      // No actives el modo chismoso en contraseña
                      //_isChecking!.change(false);
                    }

                    if (_isHandsUp != null) {
                      _isHandsUp!.change(true);
                    }
                  },
                  obscureText: _isObscure,
                  decoration: InputDecoration(
                    hintText: "Contraseña",
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      onPressed: () {
                        // Refrescar el ícono
                        setState(() {
                          _isObscure = !_isObscure;
                        });
                      },
                      icon: Icon(
                        _isObscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                //H1.C "¿Olvidaste tu contraseña?" abre el diálogo
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _showForgotPasswordDialog,
                    child: const Text(
                      "¿Olvidaste tu contraseña?",
                      style: TextStyle(
                        color: Colors.white70,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                //Botón de Login
                MaterialButton(
                  //Toma todo el ancho posible
                  minWidth: screenSize.width,
                  height: 50,
                  color: GStoreColors.purple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  //Deshabilitado mientras carga (evita iniciar sesión dos veces)
                  onPressed: _busy ? null : _onLogin,
                  disabledColor: GStoreColors.purple,
                  //5.9 Mostrar CircularProgressIndicator si está cargando, o el texto Login
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Iniciar sesión",
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                ),
                const SizedBox(height: 12),
                //H2.C Botón "Continuar con Google"
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(screenSize.width, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _busy ? null : _onGoogleLogin,
                  icon: _isGoogleLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'G',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                  label: const Text(
                    'Continuar con Google',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                //Botón "Continuar con GitLab" (Supabase Auth)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(screenSize.width, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _busy ? null : _onGitLabLogin,
                  icon: _isGitLabLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.code, color: Color(0xFFFC6D26)),
                  label: const Text(
                    'Continuar con GitLab',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: screenSize.width,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("¿No tienes cuenta?"),
                      TextButton(
                        //H1.B "Regístrate" navega al registro con push (para poder regresar)
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignUpScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Regístrate",
                          style: TextStyle(
                            color: GStoreColors.neon,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  @override
  void dispose() {
    //2.4 Liberar memoria o recursos en los FocusNode
    _emailFocus.dispose();
    _passwordFocus.dispose();
    //3.5 Liberar
    _typingDebounce?.cancel();
    //Liberar la máquina de estados del osito
    _controller?.dispose();
    //Dejar de escuchar a Supabase
    _supabaseSub?.cancel();
    //Liberar los controllers de texto
    emailCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }


}