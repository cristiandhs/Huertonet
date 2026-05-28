import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../services/auth_storage.dart';
import '../../widgets/app_bar_custom.dart';
import '../login/login_screen.dart';
import '../zonas/zonas_screen.dart';
import 'admin_assignments_screen.dart';
import 'admin_calendar_screen.dart';
import 'admin_stats_screen.dart';
import 'admin_users_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  static const String routeName = '/admin-dashboard';

  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  String? _userName;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _cargarUsuario();
  }

  Future<void> _cargarUsuario() async {
    final name = await AuthStorage.getUserName();
    if (!mounted) return;
    setState(() {
      _userName = name ?? 'Administrador';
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
        Navigator.pushNamed(context, AdminAssignmentsScreen.routeName);
        break;
      case 2:
        Navigator.pushNamed(context, AdminCalendarScreen.routeName);
        break;
      case 3:
        Navigator.pushNamed(context, AdminStatsScreen.routeName);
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
            Text('Panel administrativo',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          _AdminSectionCard(
            title: 'Zonas de cultivo',
            description: 'Crea y organiza parcelas con su estado actual.',
            icon: Icons.eco_outlined,
            onTap: () => Navigator.pushNamed(context, ZonasScreen.routeName),
          ),
          const SizedBox(height: 16),
          _AdminSectionCard(
            title: 'Asignacion de responsables',
            description: 'Asigna participantes a cada parcela disponible.',
            icon: Icons.assignment_ind_outlined,
            onTap: () =>
                Navigator.pushNamed(context, AdminAssignmentsScreen.routeName),
          ),
          const SizedBox(height: 16),
          _AdminSectionCard(
            title: 'Calendario de tareas',
            description: 'Planifica siembras, riegos y actividades comunitarias.',
            icon: Icons.event_outlined,
            onTap: () =>
                Navigator.pushNamed(context, AdminCalendarScreen.routeName),
          ),
          const SizedBox(height: 16),
          _AdminSectionCard(
            title: 'Estadisticas e impacto',
            description: 'Visualiza participacion por zona y horas acumuladas.',
            icon: Icons.bar_chart_outlined,
            onTap: () => Navigator.pushNamed(context, AdminStatsScreen.routeName),
          ),
          const SizedBox(height: 16),
          _AdminSectionCard(
            title: 'Usuarios registrados',
            description: 'Consulta la lista de usuarios inscritos en la app.',
            icon: Icons.people_outline,
            onTap: () => Navigator.pushNamed(context, AdminUsersScreen.routeName),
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
            icon: _NavIcon(icon: Icons.assignment_ind_outlined),
            label: 'Responsables',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.event_outlined),
            label: 'Calendario',
          ),
          BottomNavigationBarItem(
            icon: _NavIcon(icon: Icons.bar_chart_outlined),
            label: 'Estadisticas',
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

class _AdminSectionCard extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onTap;
  final IconData icon;

  const _AdminSectionCard({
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
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppTheme.secondaryColor, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
