/// Clase base para representar errores propios de la aplicación.
/// Permite manejar errores de forma centralizada y descriptiva.
class AppError {
  final String mensaje;
  final String? detalles;

  const AppError({required this.mensaje, this.detalles});

  @override
  String toString() {
    if (detalles != null) return 'AppError: $mensaje ($detalles)';
    return 'AppError: $mensaje';
  }
}
