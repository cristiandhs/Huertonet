import 'package:flutter/material.dart';
import '../../widgets/app_bar_custom.dart';
import '../../services/auth_storage.dart';
import '../../services/participaciones_services.dart';
import '../../models/participacion_registro_model.dart';
import '../login/login_screen.dart';

class BitacoraScreen extends StatefulWidget {
  static const String routeName = '/bitacora';

  const BitacoraScreen({super.key});

  @override
  State<BitacoraScreen> createState() => _BitacoraScreenState();
}

class _BitacoraScreenState extends State<BitacoraScreen> {
  final ParticipacionesServices _participacionesServices =
      ParticipacionesServices();
  String _userName = 'Usuario';

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final name = await AuthStorage.getUserName();
    if (!mounted) return;
    setState(() {
      _userName = name ?? 'Usuario';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCustom(
        onLogout: () async {
          await AuthStorage.clearSession();
          if (!context.mounted) return;
          Navigator.pushReplacementNamed(context, LoginScreen.routeName);
        },
      ),
      body: StreamBuilder<List<ParticipacionRegistroModel>>(
        stream: _participacionesServices.watchByParticipante(_userName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar bitacora.'));
          }
          final registros = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Bitacora', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(
                'Historial de actividades',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              if (registros.isEmpty)
                const Text('No hay registros de actividades.'),
              ...registros.map(
                (registro) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history),
                  title: Text(
                    "${registro.zonaNombre} - ${registro.fecha.toString().split(' ').first}",
                  ),
                  subtitle: Text(
                    "Horas: ${registro.horas} · ${registro.tareas.join(', ')}",
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
