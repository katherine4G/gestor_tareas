import '../constants/app_constants.dart';

/// Utilidades de validación reutilizables en toda la app.
class Validators {
  /// Valida que el texto de una tarea no esté vacío.
  /// Retorna el mensaje de error, o null si es válido.
  static String? validarTarea(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppConstants.errorTareaVacia;
    }
    return null;
  }
}
