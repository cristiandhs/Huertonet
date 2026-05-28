import 'package:flutter/material.dart';
import '../../services/auth_storage.dart';
import '../../widgets/app_bar_custom.dart';
import '../login/login_screen.dart';

class EducacionScreen extends StatelessWidget {
  static const String routeName = '/educacion';

  const EducacionScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    await AuthStorage.clearSession();
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCustom(onLogout: () => _cerrarSesion(context)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Educacion', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          const ListTile(
            leading: Icon(Icons.menu_book_outlined),
            title: Text('Guia de siembra basica'),
            subtitle: Text('Buenas practicas para iniciar tu parcela.'),
          ),
          const ListTile(
            leading: Icon(Icons.menu_book_outlined),
            title: Text('Control de riego'),
            subtitle: Text('Frecuencias recomendadas por cultivo.'),
          ),
          const ListTile(
            leading: Icon(Icons.menu_book_outlined),
            title: Text('Manejo de compost'),
            subtitle: Text('Como mejorar la fertilidad del suelo.'),
          ),
        ],
      ),
    );
  }
}
