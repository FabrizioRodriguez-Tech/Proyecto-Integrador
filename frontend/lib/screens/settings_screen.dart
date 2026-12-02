import 'package:flutter/material.dart';
import '../theme/gstore_theme.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

//H2.C Pantalla de Configuración con el gafete de perfil del usuario
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  //Fecha legible: 24/11/2026 13:45
  String _formatDate(DateTime? date) {
    if (date == null) return '—';
    final d = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    //Usuario autenticado actualmente
    final User? user = FirebaseAuth.instance.currentUser;

    final String email = user?.email ?? 'Sin correo';
    final String name = user?.displayName ?? email.split('@').first;
    final String? photoUrl = user?.photoURL;
    final bool isGoogle =
        user?.providerData.any((p) => p.providerId == 'google.com') ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Mi perfil',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          //Gafete de perfil
          Card(
            elevation: 4,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                //Encabezado del gafete
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [GStoreColors.purple, Color(0xFF00B8D4)],
                    ),
                  ),
                  child: Column(
                    children: [
                      //Foto de Google o avatar con la inicial
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: GStoreColors.surface,
                          backgroundImage:
                              photoUrl != null ? NetworkImage(photoUrl) : null,
                          child: photoUrl == null
                              ? Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: GStoreColors.neon),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Chip(
                        avatar: Icon(isGoogle ? Icons.g_mobiledata : Icons.email, size: 18),
                        label: Text(isGoogle ? 'Cuenta de Google' : 'Correo y contraseña'),
                      ),
                    ],
                  ),
                ),
                //Datos del gafete
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Correo'),
                  subtitle: Text(email),
                ),
                ListTile(
                  leading: const Icon(Icons.fingerprint),
                  title: const Text('UID'),
                  subtitle: Text(user?.uid ?? '—'),
                  trailing: IconButton(
                    tooltip: 'Copiar UID',
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: user?.uid ?? ''));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('UID copiado')),
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Cuenta creada'),
                  subtitle: Text(_formatDate(user?.metadata.creationTime)),
                ),
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Último acceso'),
                  subtitle: Text(_formatDate(user?.metadata.lastSignInTime)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          const Text('Cuenta',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () => AuthService.signOut(context),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
