import 'package:flutter/material.dart';
import '../../models/parcela_model.dart';
import '../../models/participante_model.dart';
import '../../services/auth_storage.dart';
import '../../services/participantes_services.dart';
import '../../services/zonas_services.dart';
import '../../widgets/app_bar_custom.dart';
import '../login/login_screen.dart';

class AdminAssignmentsScreen extends StatefulWidget {
  static const String routeName = '/admin-responsables';

  const AdminAssignmentsScreen({super.key});

  @override
  State<AdminAssignmentsScreen> createState() => _AdminAssignmentsScreenState();
}

class _AdminAssignmentsScreenState extends State<AdminAssignmentsScreen> {
  final ZonasServices _zonasServices = ZonasServices();
  final ParticipantesServices _participantesServices = ParticipantesServices();

  Color _estadoColor(String estado) {
    switch (estado) {
      case 'Disponible':
        return Colors.green.shade100;
      case 'En uso':
        return Colors.orange.shade100;
      case 'En mantenimiento':
        return Colors.blueGrey.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  Future<void> _asignarResponsable(
    ParcelaModel zona,
    ParticipanteModel? participante,
  ) async {
    await _zonasServices.setResponsable(
      zonaId: zona.id,
      responsableId: participante?.id,
      responsableNombre: participante?.nombreCompleto,
    );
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
          return StreamBuilder<List<ParticipanteModel>>(
            stream: _participantesServices.watchAll(),
            builder: (context, participantesSnapshot) {
              if (participantesSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (participantesSnapshot.hasError) {
                return const Center(
                    child: Text('Error al cargar responsables.'));
              }
              final responsables = participantesSnapshot.data ?? [];
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Asignacion de responsables',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  if (zonas.isEmpty)
                    const Text('No hay zonas registradas.'),
                  ...zonas.map(
                    (zona) {
                      final selectedId = responsables
                              .any((item) => item.id == zona.responsableId)
                          ? zona.responsableId ?? ''
                          : '';
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                zona.nombre,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Chip(
                                    label: Text(zona.estado),
                                    backgroundColor: _estadoColor(zona.estado),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Responsable: ${zona.responsableNombre ?? 'Sin asignar'}',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: selectedId.isEmpty ? '' : selectedId,
                                decoration: const InputDecoration(
                                  labelText: 'Responsable asignado',
                                ),
                                items: [
                                  const DropdownMenuItem(
                                    value: '',
                                    child: Text('Sin asignar'),
                                  ),
                                  ...responsables.map(
                                    (responsable) => DropdownMenuItem(
                                      value: responsable.id,
                                      child: Text(responsable.nombreCompleto),
                                    ),
                                  ),
                                ],
                                onChanged: (value) async {
                                  if (value == null) return;
                                  final responsable = responsables
                                      .where((item) => item.id == value)
                                      .toList();
                                  await _asignarResponsable(
                                    zona,
                                    responsable.isEmpty
                                        ? null
                                        : responsable.first,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
