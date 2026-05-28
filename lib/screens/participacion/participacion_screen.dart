import 'package:flutter/material.dart';
import '../../models/parcela_model.dart';
import '../../models/participacion_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/parcela_card.dart';
import '../../widgets/app_bar_custom.dart';
import '../../services/auth_storage.dart';
import '../../services/participantes_services.dart';
import '../../services/zonas_services.dart';
import '../../services/participaciones_services.dart';
import '../../models/participacion_registro_model.dart';
import '../login/login_screen.dart';
import 'inscripcion_screen.dart';
import 'bitacora_screen.dart';

class ParticipacionScreen extends StatefulWidget {
  static const String routeName = '/participacion';

  const ParticipacionScreen({super.key});

  @override
  State<ParticipacionScreen> createState() => _ParticipacionScreenState();
}

class _ParticipacionScreenState extends State<ParticipacionScreen> {
  final ZonasServices _zonasServices = ZonasServices();
  final ParticipantesServices _participantesServices = ParticipantesServices();
  final ParticipacionesServices _participacionesServices =
      ParticipacionesServices();
  String _zonaSeleccionadaId = '';
  String _zonaSeleccionadaNombre = '';
  bool _isSaving = false;

  final Map<String, bool> _tareas = {
    'Siembra': false,
    'Poda': false,
    'Riego': false,
    'Limpieza': false,
  };

  final TextEditingController _horasController = TextEditingController();

  Future<void> _registrar() async {
    if (_isSaving) return;
    final horasText = _horasController.text.trim();
    final horas = double.tryParse(horasText.replaceAll(',', '.'));
    if (_zonaSeleccionadaId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione una zona.')),
      );
      return;
    }
    if (horas == null || horas <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingrese horas validas.')),
      );
      return;
    }

    final tareasSeleccionadas = _tareas.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    setState(() => _isSaving = true);
    try {
      final nombre = await AuthStorage.getUserName() ?? 'Usuario';
      final registro = ParticipacionRegistroModel(
        id: '',
        participanteNombre: nombre,
        zonaId: _zonaSeleccionadaId,
        zonaNombre: _zonaSeleccionadaNombre,
        horas: horas,
        tareas: tareasSeleccionadas,
        fecha: DateTime.now(),
      );
      await _participacionesServices.add(registro);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Participación registrada.'),
          action: SnackBarAction(
            label: 'Ver bitácora',
            onPressed: () {
              Navigator.pushNamed(context, BitacoraScreen.routeName);
            },
          ),
        ),
      );
      _horasController.clear();
      setState(() {
        for (final key in _tareas.keys) {
          _tareas[key] = false;
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al registrar participación.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _horasController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBarCustom(
        onLogout: () async {
          await AuthStorage.clearSession();
          if (!context.mounted) return;
          Navigator.pushReplacementNamed(context, LoginScreen.routeName);
        },
      ),
      body: StreamBuilder<List<ParcelaModel>>(
        stream: _zonasServices.watchAll(),
        builder: (context, zonasSnapshot) {
          if (zonasSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (zonasSnapshot.hasError) {
            return const Center(child: Text('Error al cargar zonas.'));
          }
          final zonas = zonasSnapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Mi Participación', style: textTheme.titleLarge),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          InscripcionScreen.routeName,
                        );
                      },
                      child: const Text('Inscripción'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          BitacoraScreen.routeName,
                        );
                      },
                      child: const Text('Bitácora'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (zonas.isEmpty)
                const Text('No hay zonas registradas.'),
              ...zonas.map(
                (zona) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ParcelaCard(
                    nombre: zona.nombre,
                    tamano: zona.tamano,
                    categoria: zona.categoria,
                    cultivos: zona.cultivos,
                    estado: zona.estado,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Participantes inscritos', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              StreamBuilder<List<ParticipacionModel>>(
                stream: _participantesServices.watchAll().map(
                      (items) => items
                          .map(
                            (p) => ParticipacionModel(
                              participante: p.nombreCompleto,
                              tarea: p.experiencia,
                            ),
                          )
                          .toList(),
                    ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Text('Error al cargar participantes.');
                  }
                  final participantes = snapshot.data ?? [];
                  if (participantes.isEmpty) {
                    return const Text('No hay participantes inscritos.');
                  }
                  return Column(
                    children: participantes
                        .map(
                          (participante) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(participante.participante),
                            subtitle: Text('Tarea: ${participante.tarea}'),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Registro de horas', style: textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Selecciona zona, tareas y horas antes de registrar.',
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _zonaSeleccionadaId.isEmpty
                            ? ''
                            : _zonaSeleccionadaId,
                        decoration: const InputDecoration(
                          labelText: 'Zona',
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: '',
                            child: Text('Seleccione una zona'),
                          ),
                          ...zonas.map(
                            (zona) => DropdownMenuItem(
                              value: zona.id,
                              child: Text(zona.nombre),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          final selectedId = value ?? '';
                          final selected = zonas
                              .where((zona) => zona.id == selectedId)
                              .toList();
                          setState(() {
                            _zonaSeleccionadaId = selectedId;
                            _zonaSeleccionadaNombre = selected.isEmpty
                                ? ''
                                : selected.first.nombre;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Text('Tareas', style: textTheme.titleMedium),
                      const SizedBox(height: 8),
                      ..._tareas.keys.map(
                        (tarea) => CheckboxListTile(
                          value: _tareas[tarea],
                          onChanged: (value) {
                            setState(() {
                              _tareas[tarea] = value ?? false;
                            });
                          },
                          title: Text(tarea),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Horas de trabajo', style: textTheme.titleMedium),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _horasController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Horas dedicadas',
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        label: 'Registrar',
                        onPressed: _registrar,
                        isLoading: _isSaving,
                      ),
                    ],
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
