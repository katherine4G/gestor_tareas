import '../models/tarea.dart';

/// Servicio que encapsula la lógica de negocio relacionada a las tareas.
///
/// Separa las operaciones de datos de la capa de UI y del provider,
/// siguiendo el principio de responsabilidad única.
class TareaService {
  /// Crea y retorna una nueva [Tarea] con el [titulo] dado.
  /// Genera un ID único basado en el timestamp actual.
  Tarea crearTarea(String titulo) {
    return Tarea(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: titulo.trim(), // Elimina espacios al inicio/fin
    );
  }

  /// Retorna una copia de [tarea] con el estado [completada] invertido.
  /// Usar copyWith mantiene la inmutabilidad del modelo.
  Tarea alternarEstado(Tarea tarea) {
    return tarea.copyWith(completada: !tarea.completada);
  }

  /// Filtra y retorna solo las tareas pendientes de la lista dada.
  List<Tarea> obtenerPendientes(List<Tarea> tareas) {
    return tareas.where((t) => !t.completada).toList();
  }
}
