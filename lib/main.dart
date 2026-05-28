import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'app_theme.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/participacion/participacion_screen.dart';
import 'screens/register/register_screen.dart';
import 'screens/zonas/registro_parcela_screen.dart';
import 'screens/zonas/zonas_screen.dart';
import 'services/auth_storage.dart';
import 'screens/admin/admin_assignments_screen.dart';
import 'screens/admin/admin_calendar_screen.dart';
import 'screens/admin/admin_stats_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'screens/educacion/educacion_screen.dart';
import 'screens/perfil/perfil_screen.dart';
import 'screens/participacion/inscripcion_screen.dart';
import 'screens/participacion/bitacora_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const HuertonetApp());
}

class HuertonetApp extends StatelessWidget {
  const HuertonetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Huertonet',
      theme: AppTheme.theme,
      builder: (context, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.gradientTop, AppTheme.gradientBottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const _AuthGate(),
      routes: {
        LoginScreen.routeName: (context) => const LoginScreen(),
        RegisterScreen.routeName: (context) => const RegisterScreen(),
        DashboardScreen.routeName: (context) => const DashboardScreen(),
        AdminDashboardScreen.routeName: (context) =>
            const AdminDashboardScreen(),
        AdminAssignmentsScreen.routeName: (context) =>
          const AdminAssignmentsScreen(),
        AdminCalendarScreen.routeName: (context) =>
          const AdminCalendarScreen(),
        AdminStatsScreen.routeName: (context) => const AdminStatsScreen(),
        AdminUsersScreen.routeName: (context) => AdminUsersScreen(),
        EducacionScreen.routeName: (context) => const EducacionScreen(),
        PerfilScreen.routeName: (context) => const PerfilScreen(),
        InscripcionScreen.routeName: (context) => const InscripcionScreen(),
        BitacoraScreen.routeName: (context) => const BitacoraScreen(),
        ZonasScreen.routeName: (context) => ZonasScreen(),
        RegistroParcelaScreen.routeName: (context) =>
            const RegistroParcelaScreen(),
        ParticipacionScreen.routeName: (context) =>
            const ParticipacionScreen(),
      },
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AuthStorage.isLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final isLoggedIn = snapshot.data ?? false;
        if (!isLoggedIn) return const LoginScreen();

        return FutureBuilder<String?>(
          future: AuthStorage.getRole(),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final role = roleSnapshot.data ?? 'usuario';
            if (role == 'admin') {
              return const AdminDashboardScreen();
            }

            return const DashboardScreen();
          },
        );
      },
    );
  }
}
