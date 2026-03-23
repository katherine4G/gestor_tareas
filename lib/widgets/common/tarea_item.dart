import 'package:flutter/material.dart';
import '../../models/tarea.dart';
import '../../core/theme/app_theme.dart';

/// Widget reutilizable que representa visualmente una tarea individual.
///
/// Muestra:
/// - Un [Checkbox] para marcar/desmarcar la tarea.
/// - El título con tachado si está completada.
/// - Un botón para eliminarla.
///
/// Recibe callbacks para que la lógica permanezca en el provider,
/// manteniendo este widget como "tonto" (solo presenta datos).
class TareaItem extends StatelessWidget {
  /// La tarea a mostrar.
  final Tarea tarea;

  /// Callback ejecutado al tocar el checkbox (alterna completada/pendiente).
  final VoidCallback onToggle;

  /// Callback ejecutado al tocar el botón de eliminar.
  final VoidCallback onEliminar;

  const TareaItem({
    super.key,
    required this.tarea,
    required this.onToggle,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Card(
        elevation: tarea.completada ? 0 : 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: tarea.completada ? Colors.grey[100] : Colors.white,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),

          // ── Checkbox a la izquierda ────────────────────────────────────────
          leading: Checkbox(
            value: tarea.completada,
            onChanged: (_) => onToggle(),
          ),

          // ── Título de la tarea ─────────────────────────────────────────────
          title: Text(
            tarea.titulo,
            style: TextStyle(
              fontSize: 16,
              // Tacha el texto si la tarea está completada
              decoration: tarea.completada ? TextDecoration.lineThrough : null,
              color: tarea.completada ? Colors.grey : Colors.black87,
              fontWeight: tarea.completada
                  ? FontWeight.normal
                  : FontWeight.w500,
            ),
          ),

          // ── Botón de eliminar a la derecha ─────────────────────────────────
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            color: AppTheme.errorColor,
            tooltip: 'Eliminar tarea',
            onPressed: onEliminar,
          ),
        ),
      ),
    );
  }
}
