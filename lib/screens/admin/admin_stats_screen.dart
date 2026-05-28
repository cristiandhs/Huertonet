import 'package:flutter/material.dart';
import '../../models/parcela_model.dart';
import '../../models/participante_model.dart';
import '../../models/participacion_registro_model.dart';
import '../../services/auth_storage.dart';
import '../../services/participantes_services.dart';
import '../../services/participaciones_services.dart';
import '../../services/zonas_services.dart';
import '../../widgets/app_bar_custom.dart';
import '../login/login_screen.dart';

class AdminStatsScreen extends StatelessWidget {
  static const String routeName = '/admin-estadisticas';

  const AdminStatsScreen({super.key});

  String _zonaLabel(String? zona) {
    final value = zona?.trim() ?? '';
    return value.isEmpty ? 'Sin zona' : value;
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    await AuthStorage.clearSession();
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCustom(onLogout: () => _cerrarSesion(context)),
      body: StreamBuilder<List<ParcelaModel>>(
        stream: ZonasServices().watchAll(),
        builder: (context, zonasSnapshot) {
          if (zonasSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (zonasSnapshot.hasError) {
            return const Center(child: Text('Error al cargar zonas.'));
          }
          final zonas = zonasSnapshot.data ?? [];
          return StreamBuilder<List<ParticipanteModel>>(
            stream: ParticipantesServices().watchAll(),
            builder: (context, participantesSnapshot) {
              if (participantesSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (participantesSnapshot.hasError) {
                return const Center(
                    child: Text('Error al cargar participantes.'));
              }
              final participantes = participantesSnapshot.data ?? [];
              return StreamBuilder<List<ParticipacionRegistroModel>>(
                stream: ParticipacionesServices().watchAll(),
                builder: (context, participacionesSnapshot) {
                  if (participacionesSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (participacionesSnapshot.hasError) {
                    return const Center(
                        child: Text('Error al cargar participaciones.'));
                  }
                  final participaciones = participacionesSnapshot.data ?? [];

                  final zonasNombres = <String>{
                    ...zonas.map((zona) => _zonaLabel(zona.nombre)),
                    ...participantes.map(
                      (p) => _zonaLabel(p.zonaDisponible),
                    ),
                    ...participaciones.map(
                      (p) => _zonaLabel(p.zonaNombre),
                    ),
                  }.toList()
                    ..sort();

                  final participantesPorZona = <String, int>{};
                  for (final participante in participantes) {
                    final zona = _zonaLabel(participante.zonaDisponible);
                    participantesPorZona[zona] =
                        (participantesPorZona[zona] ?? 0) + 1;
                  }

                  final horasPorZona = <String, double>{};
                  for (final registro in participaciones) {
                    final zona = _zonaLabel(registro.zonaNombre);
                    horasPorZona[zona] =
                        (horasPorZona[zona] ?? 0) + registro.horas;
                  }

                  final totalHoras = horasPorZona.values.fold<double>(
                    0,
                    (sum, value) => sum + value,
                  );

                  final participacionMetrics = zonasNombres.map((zona) {
                    final count = participantesPorZona[zona] ?? 0;
                    return '$zona: $count participantes';
                  }).toList();

                  final horasMetrics = zonasNombres.map((zona) {
                    final horas = horasPorZona[zona] ?? 0;
                    return '$zona: ${horas.toStringAsFixed(1)} horas';
                  }).toList();

                  final maxParticipantes = participantesPorZona.values
                      .fold<int>(0, (max, value) => value > max ? value : max);
                  final maxHoras = horasPorZona.values.fold<double>(
                    0,
                    (max, value) => value > max ? value : max,
                  );

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'Estadisticas e impacto ambiental',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _HighlightCard(
                              title: 'Zonas',
                              value: zonas.length.toString(),
                              subtitle: 'Total registradas',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _HighlightCard(
                              title: 'Participantes',
                              value: participantes.length.toString(),
                              subtitle: 'Inscripciones activas',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _HighlightCard(
                        title: 'Horas comunitarias',
                        value: totalHoras.toStringAsFixed(1),
                        subtitle: 'Total general',
                      ),
                      const SizedBox(height: 16),
                      _BarChartCard(
                        title: 'Participacion por zona',
                        rows: participacionMetrics
                            .map((line) {
                              final parts = line.split(':');
                              final zona = parts.first.trim();
                              final count = participantesPorZona[zona] ?? 0;
                              return _BarRowData(
                                label: zona,
                                value: count.toDouble(),
                              );
                            })
                            .toList(),
                        maxValue: maxParticipantes.toDouble(),
                        suffix: ' participantes',
                        showDecimals: false,
                      ),
                      const SizedBox(height: 16),
                      _BarChartCard(
                        title: 'Horas por zona',
                        rows: horasMetrics
                            .map((line) {
                              final parts = line.split(':');
                              final zona = parts.first.trim();
                              final horas = horasPorZona[zona] ?? 0;
                              return _BarRowData(
                                label: zona,
                                value: horas,
                              );
                            })
                            .toList(),
                        maxValue: maxHoras,
                        suffix: ' h',
                        showDecimals: true,
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;

  const _HighlightCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              value,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _BarChartCard extends StatelessWidget {
  final String title;
  final List<_BarRowData> rows;
  final double maxValue;
  final String suffix;
  final bool showDecimals;

  const _BarChartCard({
    required this.title,
    required this.rows,
    required this.maxValue,
    required this.suffix,
    required this.showDecimals,
  });

  @override
  Widget build(BuildContext context) {
    final safeMax = maxValue <= 0 ? 1 : maxValue;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...rows.map((row) {
              final percent = row.value / safeMax;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(row.label),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          flex: (percent * 100).round().clamp(1, 100),
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.green.shade300,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: (100 - (percent * 100).round()).clamp(0, 100),
                          child: Container(
                            height: 10,
                            color: Colors.transparent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          showDecimals
                              ? '${row.value.toStringAsFixed(1)}$suffix'
                              : '${row.value.toStringAsFixed(0)}$suffix',
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _BarRowData {
  final String label;
  final double value;

  const _BarRowData({required this.label, required this.value});
}
