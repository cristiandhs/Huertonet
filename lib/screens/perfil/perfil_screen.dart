import 'package:flutter/material.dart';
import '../../services/auth_storage.dart';
import '../../widgets/app_bar_custom.dart';
import '../login/login_screen.dart';

class PerfilScreen extends StatefulWidget {
  static const String routeName = '/perfil';

  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  String? _nombre;
  String? _rol;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final nombre = await AuthStorage.getUserName();
    final rol = await AuthStorage.getRole();
    if (!mounted) return;
    setState(() {
      _nombre = nombre ?? 'Usuario';
      _rol = rol ?? 'usuario';
    });
  }

  Future<void> _cerrarSesion() async {
    await AuthStorage.clearSession();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCustom(onLogout: _cerrarSesion),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Perfil', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('Nombre: ${_nombre ?? ''}'),
            const SizedBox(height: 8),
            Text('Rol actual: ${_rol ?? ''}'),
          ],
        ),
      ),
    );
  }
}
