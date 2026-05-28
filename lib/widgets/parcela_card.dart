import 'package:flutter/material.dart';
import '../app_theme.dart';

class ParcelaCard extends StatelessWidget {
  final String nombre;
  final String tamano;
  final String categoria;
  final String cultivos;
  final String estado;

  const ParcelaCard({
    super.key,
    required this.nombre,
    required this.tamano,
    required this.categoria,
    required this.cultivos,
    required this.estado,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: AppTheme.lightGreen,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(nombre, style: textTheme.titleMedium),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    estado,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Tamaño: $tamano', style: textTheme.bodyMedium),
            Text('Categoría: $categoria', style: textTheme.bodyMedium),
            Text('Cultivos: $cultivos', style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
