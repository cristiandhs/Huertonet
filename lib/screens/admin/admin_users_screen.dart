import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/auth_storage.dart';
import '../../services/usuarios_services.dart';
import '../../widgets/app_bar_custom.dart';
import '../login/login_screen.dart';

class AdminUsersScreen extends StatelessWidget {
  static const String routeName = '/admin-usuarios';

  AdminUsersScreen({super.key});

  final UsuariosServices _usuariosServices = UsuariosServices();

  Future<void> _cerrarSesion(BuildContext context) async {
    await AuthStorage.clearSession();
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCustom(onLogout: () => _cerrarSesion(context)),
      body: StreamBuilder<List<UserModel>>(
        stream: _usuariosServices.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar usuarios.'));
          }
          final usuarios = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Usuarios registrados',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (usuarios.isEmpty)
                const Text('No hay usuarios registrados.'),
              ...usuarios.map(
                (usuario) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline),
                  title: Text(usuario.nombreCompleto),
                  subtitle: Text('${usuario.correo} • ${usuario.telefono}'),
                  trailing: Text(usuario.zona),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
