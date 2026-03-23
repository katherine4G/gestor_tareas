// flutter_riverpod es el paquete que trae Riverpod adaptado para Flutter.
// Riverpod es una alternativa moderna a Provider: más segura en tipos,
// no depende del árbol de widgets (BuildContext) y facilita las pruebas.
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importamos el modelo Tarea existente — no necesitamos crear uno nuevo.
import '../models/tarea.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ¿QUÉ ES StateNotifier?
//
// StateNotifier<T> es una clase de Riverpod que maneja un estado inmutable
// de tipo T. En este caso T = List<Tarea>.
//
// Regla principal: NUNCA modificar el estado directamente.
//   ❌ state.add(algo)       → INCORRECTO (muta la lista original)
//   ✅ state = [...state, algo] → CORRECTO (crea una lista nueva)
//
// Inmutabilidad garantiza que Riverpod detecte el cambio y
// notifique a los widgets que están escuchando.
// ─────────────────────────────────────────────────────────────────────────────
class TareasNotifier extends StateNotifier<List<Tarea>> {
  // super([]) inicializa el estado con una lista vacía de tareas.
  // Es el equivalente al constructor de ChangeNotifier con _tareas = [].
  TareasNotifier() : super([]);

  // ── AGREGAR TAREA ──────────────────────────────────────────────────────────
  // Recibe un titulo (String), crea una Tarea y la agrega al estado.
  void agregarTarea(String titulo) {
    // Validamos que el título no esté vacío antes de agregar.
    if (titulo.trim().isEmpty) return;

    // Creamos la nueva tarea con un ID basado en timestamp (único por milisegundo).
    final nuevaTarea = Tarea(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // ID único
      titulo: titulo.trim(), // Quitamos espacios sobrantes
      // completada: false  ← ya es el valor por defecto del modelo
    );

    // Actualizamos el estado creando una NUEVA lista con todos los
    // elementos anteriores (...state) más la tarea nueva.
    // El spread operator (...) "desempaqueta" los elementos de state.
    state = [...state, nuevaTarea];
    // Riverpod detecta que state cambió y reconstruye los widgets automáticamente.
    // No necesitamos llamar notifyListeners() — Riverpod lo hace solo.
  }

  // ── ELIMINAR TAREA ─────────────────────────────────────────────────────────
  // Recibe el índice (posición en la lista) de la tarea a eliminar.
  void eliminarTarea(int index) {
    // Creamos una nueva lista sin el elemento en la posición [index].
    // toList() convierte el Iterable resultante de where() en List<Tarea>.
    final nuevaLista = state
        .where(
          (tarea) => state.indexOf(tarea) != index, // Excluye el índice dado
        )
        .toList();

    // Asignamos la nueva lista al estado — esto notifica a los widgets.
    state = nuevaLista;
  }

  // ── TOGGLE TAREA (completar / descompletar) ───────────────────────────────
  // Recibe el índice de la tarea y alterna su estado "completada".
  void toggleTarea(int index) {
    // map() recorre cada tarea de la lista y genera una nueva versión.
    state = state
        .indexed // .indexed da pares (índice, elemento)
        .map((par) {
          final i = par.$1; // Posición actual en la lista
          final tarea = par.$2; // La tarea en esa posición

          // Si es la tarea que queremos cambiar, retornamos una copia
          // con el campo 'completada' invertido (!tarea.completada).
          // copyWith() crea un objeto nuevo sin mutar el original.
          if (i == index) {
            return tarea.copyWith(completada: !tarea.completada);
          }

          // Si no es la tarea objetivo, la retornamos sin cambios.
          return tarea;
        })
        .toList(); // Convertimos el resultado del map() a List<Tarea>
    // Al asignar la nueva lista, Riverpod notifica a los widgets.
  }

  // ── GETTER DE PENDIENTES ───────────────────────────────────────────────────
  // Retorna cuántas tareas hay sin completar.
  // No es un método que cambia estado, solo calcula un valor.
  int get cantidadPendientes =>
      state.where((tarea) => !tarea.completada).length;
}

// ─────────────────────────────────────────────────────────────────────────────
// ¿QUÉ ES UN StateNotifierProvider?
//
// Es la "puerta de acceso" al TareasNotifier.
// Los widgets usan este provider para leer el estado o llamar métodos.
//
// Sintaxis: StateNotifierProvider<TipoNotifier, TipoEstado>
//   - TipoNotifier → TareasNotifier (la clase que maneja la lógica)
//   - TipoEstado   → List<Tarea>    (lo que los widgets van a leer)
//
// Se declara como variable global para que sea accesible desde cualquier
// archivo que lo importe. Esto es diferente a Provider, donde el
// ChangeNotifierProvider se coloca en el árbol de widgets.
// ─────────────────────────────────────────────────────────────────────────────
final tareasProvider = StateNotifierProvider<TareasNotifier, List<Tarea>>(
  // (ref) es la referencia de Riverpod. Permite leer otros providers
  // si fuera necesario. Aquí simplemente creamos el TareasNotifier.
  (ref) => TareasNotifier(),
);
