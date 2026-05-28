import 'package:flutter/material.dart';
import '../../services/auth_storage.dart';
import '../../widgets/app_bar_custom.dart';
import '../login/login_screen.dart';

class AdminCalendarScreen extends StatefulWidget {
  static const String routeName = '/admin-calendario';

  const AdminCalendarScreen({super.key});

  @override
  State<AdminCalendarScreen> createState() => _AdminCalendarScreenState();
}

class _AdminCalendarScreenState extends State<AdminCalendarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fechaController = TextEditingController();
  final _responsableController = TextEditingController();

  String _tarea = 'Siembra';

  final List<Map<String, String>> _tareasProgramadas = [
    {
      'tarea': 'Riego',
      'fecha': '2026-05-22',
      'responsable': 'Carlos Rojas',
    },
    {
      'tarea': 'Poda',
      'fecha': '2026-05-24',
      'responsable': 'Mariana Lopez',
    },
  ];

  Future<void> _cerrarSesion() async {
    await AuthStorage.clearSession();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  @override
  void dispose() {
    _fechaController.dispose();
    _responsableController.dispose();
    super.dispose();
  }

  void _agregarTarea() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _tareasProgramadas.add({
        'tarea': _tarea,
        'fecha': _fechaController.text.trim(),
        'responsable': _responsableController.text.trim(),
      });
      _fechaController.clear();
      _responsableController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCustom(onLogout: _cerrarSesion),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Calendario de tareas',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _tarea,
                  decoration: const InputDecoration(labelText: 'Actividad'),
                  items: const [
                    DropdownMenuItem(value: 'Siembra', child: Text('Siembra')),
                    DropdownMenuItem(value: 'Riego', child: Text('Riego')),
                    DropdownMenuItem(value: 'Poda', child: Text('Poda')),
                    DropdownMenuItem(value: 'Limpieza', child: Text('Limpieza')),
                    DropdownMenuItem(value: 'Cosecha', child: Text('Cosecha')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _tarea = value);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fechaController,
                  decoration:
                      const InputDecoration(labelText: 'Fecha (AAAA-MM-DD)'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingrese la fecha';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _responsableController,
                  decoration:
                      const InputDecoration(labelText: 'Responsable'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingrese el responsable';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _agregarTarea,
                    child: const Text('Agregar actividad'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ..._tareasProgramadas.map(
            (tarea) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_note),
              title: Text('${tarea['tarea']} - ${tarea['fecha']}'),
              subtitle: Text('Responsable: ${tarea['responsable']}'),
            ),
          ),
        ],
      ),
    );
  }
}
