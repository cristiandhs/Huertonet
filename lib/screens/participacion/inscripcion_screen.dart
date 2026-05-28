import 'package:flutter/material.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/app_bar_custom.dart';
import '../../services/auth_storage.dart';
import '../../services/participantes_services.dart';
import '../../models/participante_model.dart';
import '../login/login_screen.dart';
import 'participacion_screen.dart';

class InscripcionScreen extends StatefulWidget {
  static const String routeName = '/inscripcion';

  const InscripcionScreen({super.key});

  @override
  State<InscripcionScreen> createState() => _InscripcionScreenState();
}

class _InscripcionScreenState extends State<InscripcionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _zonaController = TextEditingController();
  final _experienciaController = TextEditingController();
  final _participantesServices = ParticipantesServices();
  bool _isSaving = false;

  final Map<String, bool> _dias = {
    'Lunes': false,
    'Martes': false,
    'Miercoles': false,
    'Jueves': false,
    'Viernes': false,
    'Sabado': false,
  };

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _zonaController.dispose();
    _experienciaController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final diasSeleccionados = _dias.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      final participante = ParticipanteModel(
        id: '',
        nombreCompleto: _nombreController.text.trim(),
        correo: _correoController.text.trim(),
        zonaDisponible: _zonaController.text.trim(),
        experiencia: _experienciaController.text.trim(),
        diasDisponibles: diasSeleccionados,
      );

      await _participantesServices.add(participante);

      if (!mounted) return;
      _nombreController.clear();
      _correoController.clear();
      _zonaController.clear();
      _experienciaController.clear();
      setState(() {
        for (final key in _dias.keys) {
          _dias[key] = false;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Inscripción registrada.'),
          action: SnackBarAction(
            label: 'Ver',
            onPressed: () {
              Navigator.pushNamed(context, ParticipacionScreen.routeName);
            },
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al guardar la inscripción.')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Inscripcion de participantes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Nombre completo',
                controller: _nombreController,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Correo electronico',
                controller: _correoController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Zona disponible',
                controller: _zonaController,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Experiencia previa',
                controller: _experienciaController,
              ),
              const SizedBox(height: 16),
              Text(
                'Dias de disponibilidad',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _dias.keys.map(
                  (dia) {
                    final selected = _dias[dia] ?? false;
                    return FilterChip(
                      label: Text(dia),
                      selected: selected,
                      onSelected: (value) {
                        setState(() {
                          _dias[dia] = value;
                        });
                      },
                    );
                  },
                ).toList(),
              ),
              const SizedBox(height: 16),
              CustomButton(
                label: 'Guardar inscripcion',
                onPressed: _guardar,
                isLoading: _isSaving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
