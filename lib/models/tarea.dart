/// Modelo que representa una tarea individual en la aplicación.
///
/// Cada tarea tiene:
/// - [id]: Identificador único generado automáticamente.
/// - [titulo]: Descripción de la tarea ingresada por el usuario.
/// - [completada]: Indica si la tarea fue marcada como completada.
class Tarea {
  final String id;
  final String titulo;
  final bool completada;

  Tarea({
    required this.id,
    required this.titulo,
    this.completada = false, // Por defecto, una tarea nueva NO está completada
  });

  /// Crea una copia de la tarea con los valores que se deseen modificar.
  /// Útil para actualizar el estado de [completada] de forma inmutable.
  Tarea copyWith({String? id, String? titulo, bool? completada}) {
    return Tarea(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      completada: completada ?? this.completada,
    );
  }

  @override
  String toString() =>
      'Tarea(id: $id, titulo: $titulo, completada: $completada)';
}
