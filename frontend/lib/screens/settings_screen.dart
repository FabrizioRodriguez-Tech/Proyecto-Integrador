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
    //Usuario autenticado: Firebase (correo o Google) o Supabase (GitLab)
    final User? user = FirebaseAuth.instance.currentUser;
    final gitlab = AuthService.gitlabUser;
    final bool isGitLab = user == null && gitlab != null;
    final Map<String, dynamic> meta = gitlab?.userMetadata ?? {};

    final String email = user?.email ?? gitlab?.email ?? 'Sin correo';
    final String name = user?.displayName ??
        (meta['full_name'] ?? meta['name'] ?? meta['user_name'])?.toString() ??
        email.split('@').first;
    final String? photoUrl = user?.photoURL ?? meta['avatar_url']?.toString();
    final String uid = user?.uid ?? gitlab?.id ?? '—';
    final DateTime? createdAt = user?.metadata.creationTime ??
        DateTime.tryParse(gitlab?.createdAt ?? '');
    final DateTime? lastSignIn = user?.metadata.lastSignInTime ??
        DateTime.tryParse(gitlab?.lastSignInAt ?? '');
    final bool isGoogle =
        user?.providerData.any((p) => p.providerId == 'google.com') ?? false;
    final String providerLabel = isGitLab
        ? 'Cuenta de GitLab'
        : isGoogle
            ? 'Cuenta de Google'
            : 'Correo y contraseña';
    final IconData providerIcon =
        isGitLab ? Icons.code : (isGoogle ? Icons.g_mobiledata : Icons.email);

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
                        avatar: Icon(providerIcon, size: 18),
                        label: Text(providerLabel),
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
                  subtitle: Text(uid),
                  trailing: IconButton(
                    tooltip: 'Copiar UID',
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: uid));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('UID copiado')),
                      );
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Cuenta creada'),
                  subtitle: Text(_formatDate(createdAt)),
                ),
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Último acceso'),
                  subtitle: Text(_formatDate(lastSignIn)),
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
