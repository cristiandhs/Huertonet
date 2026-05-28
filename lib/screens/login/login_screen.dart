import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../dashboard/dashboard_screen.dart';
import '../register/register_screen.dart';
import '../../services/auth_storage.dart';
import '../admin/admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  static const String routeName = '/login';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioController = TextEditingController();
  final _contrasenaController = TextEditingController();
  String _rolSeleccionado = 'usuario';

  final List<DropdownMenuItem<String>> _roles = const [
    DropdownMenuItem(value: 'admin', child: Text('Administrador')),
    DropdownMenuItem(value: 'usuario', child: Text('Usuario')),
  ];

  @override
  void dispose() {
    _usuarioController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  void _iniciarSesion() {
    if (_formKey.currentState?.validate() ?? false) {
      AuthStorage.saveSession(
        _usuarioController.text.trim(),
        _rolSeleccionado,
      );
      final route = _rolSeleccionado == 'admin'
          ? AdminDashboardScreen.routeName
          : DashboardScreen.routeName;
      Navigator.pushReplacementNamed(context, route);
    }
  }

  void _irARegistro() {
    Navigator.pushNamed(context, RegisterScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Column(
                  children: [
                    const Icon(Icons.spa, size: 54, color: AppTheme.primaryColor),
                    const SizedBox(height: 8),
                    Text(
                      'Huertonet',
                      style: textTheme.titleLarge?.copyWith(fontSize: 28),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                DropdownButtonFormField<String>(
                  initialValue: _rolSeleccionado,
                  items: _roles,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _rolSeleccionado = value);
                  },
                  decoration: const InputDecoration(
                    labelText: 'Rol de acceso',
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Digite usuario',
                  controller: _usuarioController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Digite contraseña',
                  controller: _contrasenaController,
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Iniciar Sesión',
                  onPressed: _iniciarSesion,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _irARegistro,
                  child: const Text('¿No tiene una cuenta? Crea una'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
