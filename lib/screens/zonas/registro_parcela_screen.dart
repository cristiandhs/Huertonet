import 'package:flutter/material.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/app_bar_custom.dart';
import '../../services/auth_storage.dart';
import '../../services/zonas_services.dart';
import '../../models/parcela_model.dart';
import '../login/login_screen.dart';

class RegistroParcelaScreen extends StatefulWidget {
  static const String routeName = '/registro-parcela';

  const RegistroParcelaScreen({super.key});

  @override
  State<RegistroParcelaScreen> createState() => _RegistroParcelaScreenState();
}

class _RegistroParcelaScreenState extends State<RegistroParcelaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _tamanoController = TextEditingController();
  final _zonasServices = ZonasServices();
  bool _isSaving = false;

  String? _categoria;
  String? _cultivo;
  String? _estado;

  final List<String> _categorias = [
    'Hortalizas y vegetales',
    'Cereales',
  ];

  final List<String> _cultivos = [
    'Tomate',
    'Lechuga',
    'Trigo',
    'Maiz',
  ];

  final List<String> _estados = [
    'Disponible',
    'En uso',
    'En mantenimiento',
  ];

  @override
  void dispose() {
    _nombreController.dispose();
    _tamanoController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_categoria == null || _cultivo == null || _estado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete todos los campos.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final parcela = ParcelaModel(
        id: '',
        nombre: _nombreController.text.trim(),
        tamano: _tamanoController.text.trim(),
        categoria: _categoria!,
        cultivos: _cultivo!,
        estado: _estado!,
      );

      await _zonasServices.add(parcela);

      if (!mounted) return;
      _nombreController.clear();
      _tamanoController.clear();
      setState(() {
        _categoria = null;
        _cultivo = null;
        _estado = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Parcela registrada.'),
          action: SnackBarAction(
            label: 'Ver zonas',
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al registrar la parcela.')),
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Registro de parcela',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Nombre',
                  controller: _nombreController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Tamaño en hectáreas',
                  controller: _tamanoController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                  ),
                  items: _categorias
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _categoria = value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _cultivo,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de cultivo',
                  ),
                  items: _cultivos
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _cultivo = value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _estado,
                  decoration: const InputDecoration(
                    labelText: 'Estado actual',
                  ),
                  items: _estados
                      .map((value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => _estado = value),
                ),
                const SizedBox(height: 24),
                CustomButton(
                  label: 'Registrar',
                  onPressed: _registrar,
                  isLoading: _isSaving,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
