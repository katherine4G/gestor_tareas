import 'package:flutter/material.dart';
import '../models/tarea.dart';
import '../services/tarea_service.dart';

/// Provider que gestiona el estado global de las tareas.
///
/// Extiende [ChangeNotifier] para notificar a los widgets
/// cuando el estado cambia (agregar, eliminar, completar tareas).
///
/// Los widgets que escuchan este provider se reconstruyen automáticamente
/// gracias a [notifyListeners()].
class TareaProvider extends ChangeNotifier {
  // Servicio que contiene la lógica de negocio de las tareas
  final TareaService _tareaService = TareaService();

  // Lista privada: solo modificable desde este provider
  List<Tarea> _tareas = [];

  // ─── Getters públicos ────────────────────────────────────────────────────────

  /// Retorna una copia inmutable de la lista de tareas.
  List<Tarea> get tareas => List.unmodifiable(_tareas);

  /// Retorna solo las tareas que NO han sido completadas.
  List<Tarea> get tareasPendientes =>
      _tareas.where((t) => !t.completada).toList();

  /// Retorna el número de tareas pendientes (para el contador).
  int get cantidadPendientes => tareasPendientes.length;

  // ─── Métodos públicos ────────────────────────────────────────────────────────

  /// Agrega una nueva tarea con el [titulo] dado.
  /// Llama al servicio para crearla y luego notifica a los widgets.
  void agregarTarea(String titulo) {
    final nuevaTarea = _tareaService.crearTarea(titulo);
    _tareas.add(nuevaTarea);
    notifyListeners(); // Avisa a los widgets que deben reconstruirse
  }

  /// Alterna el estado de completada de la tarea con el [id] dado.
  /// Si estaba pendiente, la marca como completada, y viceversa.
  void toggleTarea(String id) {
    final index = _tareas.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tareas[index] = _tareaService.alternarEstado(_tareas[index]);
      notifyListeners();
    }
  }

  /// Elimina permanentemente la tarea con el [id] dado.
  void eliminarTarea(String id) {
    _tareas.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
