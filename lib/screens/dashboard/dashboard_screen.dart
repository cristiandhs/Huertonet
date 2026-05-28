import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../widgets/app_bar_custom.dart';
import '../participacion/participacion_screen.dart';
import '../zonas/zonas_screen.dart';
import '../../services/auth_storage.dart';
import '../login/login_screen.dart';
import '../educacion/educacion_screen.dart';
import '../perfil/perfil_screen.dart';
import '../participacion/inscripcion_screen.dart';
import '../participacion/bitacora_screen.dart';

class DashboardScreen extends StatefulWidget {
  static const String routeName = '/dashboard';

  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  String? _userName;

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

  Future<void> _cerrarSesion() async {
    await AuthStorage.clearSession();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushNamed(context, ZonasScreen.routeName);
        break;
      case 1:
        Navigator.pushNamed(context, ParticipacionScreen.routeName);
        break;
      case 2:
        Navigator.pushNamed(context, EducacionScreen.routeName);
        break;
      case 3:
        Navigator.pushNamed(context, PerfilScreen.routeName);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCustom(userName: _userName, onLogout: _cerrarSesion),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'Zonas de cultivo',
            description:
                'Explora las zonas disponibles y encuentra tu lugar ideal.',
            icon: Icons.eco_outlined,
            onTap: () {
              Navigator.pushNamed(context, ZonasScreen.routeName);
            },
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Mi Participación',
            description:
                'Consulta tus tareas y el estado de la parcela asignada.',
            icon: Icons.groups_outlined,
            onTap: () {
              Navigator.pushNamed(context, ParticipacionScreen.routeName);
            },
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Inscripción de voluntarios',
            description:
                'Registra tu disponibilidad y experiencia para colaborar.',
            icon: Icons.assignment_ind_outlined,
            onTap: () {
              Navigator.pushNamed(context, InscripcionScreen.routeName);
            },
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Bitácora personal',
            description:
                'Revisa tu historial de actividades y horas dedicadas.',
            icon: Icons.history_outlined,
            onTap: () {
              Navigator.pushNamed(context, BitacoraScreen.routeName);
            },
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Educación',
            description:
                'Aprende sobre siembra, riego y buenas prácticas comunitarias.',
            icon: Icons.school_outlined,
            onTap: () {
              Navigator.pushNamed(context, EducacionScreen.routeName);
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.eco_outlined),
            label: 'Zonas',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.groups_outlined),
            label: 'Mi Participación',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.school_outlined),
            label: 'Educación',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final IconData icon;

  const _NavIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: AppTheme.lightGreen,
      child: Icon(icon, color: AppTheme.primaryColor, size: 18),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onTap;
  final IconData icon;

  const _SectionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: AppTheme.lightGreen,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(description, style: textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppTheme.secondaryColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
