import 'package:flutter/material.dart';
import '../../models/parcela_model.dart';
import '../../widgets/app_bar_custom.dart';
import '../../widgets/parcela_card.dart';
import 'registro_parcela_screen.dart';
import '../../services/auth_storage.dart';
import '../../services/zonas_services.dart';
import '../login/login_screen.dart';

class ZonasScreen extends StatefulWidget {
  static const String routeName = '/zonas';

  const ZonasScreen({super.key});

  @override
  State<ZonasScreen> createState() => _ZonasScreenState();
}

class _ZonasScreenState extends State<ZonasScreen> {
  final ZonasServices _zonasServices = ZonasServices();
  String _estadoFiltro = 'Todos';
  String? _rol;

  final List<String> _filtros = const [
    'Todos',
    'Disponible',
    'En uso',
    'En mantenimiento',
  ];

  @override
  void initState() {
    super.initState();
    _cargarRol();
  }

  Future<void> _cargarRol() async {
    final rol = await AuthStorage.getRole();
    if (!mounted) return;
    setState(() => _rol = rol ?? 'usuario');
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
      floatingActionButton: _rol == 'admin'
          ? FloatingActionButton(
              onPressed: () {
                Navigator.pushNamed(context, RegistroParcelaScreen.routeName);
              },
              child: const Icon(Icons.add),
            )
          : null,
      body: StreamBuilder<List<ParcelaModel>>(
        stream: _zonasServices.watchAll(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar zonas.'));
          }
          final zonas = snapshot.data ?? [];
          final zonasFiltradas = _estadoFiltro == 'Todos'
              ? zonas
              : zonas.where((zona) => zona.estado == _estadoFiltro).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Zonas de cultivo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _filtros.map((filtro) {
                  return ChoiceChip(
                    label: Text(filtro),
                    selected: _estadoFiltro == filtro,
                    onSelected: (_) {
                      setState(() => _estadoFiltro = filtro);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              if (zonasFiltradas.isEmpty)
                const Text('No hay zonas registradas.'),
              ...zonasFiltradas.map(
                (zona) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ParcelaCard(
                    nombre: zona.nombre,
                    tamano: zona.tamano,
                    categoria: zona.categoria,
                    cultivos: zona.cultivos,
                    estado: zona.estado,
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
