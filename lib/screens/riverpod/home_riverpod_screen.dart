import 'package:flutter/material.dart';

// ConsumerWidget y WidgetRef vienen de flutter_riverpod.
// ConsumerWidget es el equivalente Riverpod de StatelessWidget:
// permite acceder al estado de los providers a través de "ref".
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Importamos el provider global que declaramos en tarea_riverpod.dart.
import '../../riverpod/tarea_riverpod.dart';

// TareaItem ya existe y acepta callbacks — funciona con cualquier
// sistema de estado porque no conoce ni Provider ni Riverpod.
import '../../widgets/common/tarea_item.dart';

import '../../core/constants/app_constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ¿QUÉ ES ConsumerWidget?
//
// ConsumerWidget es como StatelessWidget pero con un parámetro extra "ref"
// en el método build. A través de "ref" podemos:
//
//   ref.watch(proveedor)  → lee el estado Y suscribe el widget para que
//                           se reconstruya automáticamente cuando cambie.
//
//   ref.read(proveedor)   → lee el estado UNA sola vez, sin suscribirse.
//                           Ideal para llamar métodos (agregar, eliminar)
//                           dentro de callbacks como onPressed.
//
// REGLA GENERAL:
//   - ref.watch → dentro del método build() para mostrar datos en pantalla.
//   - ref.read  → dentro de funciones/callbacks para ejecutar acciones.
// ─────────────────────────────────────────────────────────────────────────────
class HomeRiverpodScreen extends ConsumerWidget {
  const HomeRiverpodScreen({super.key});

  @override
  // "ref" es inyectado automáticamente por Riverpod — no lo instanciamos.
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch(tareasProvider) lee la lista List<Tarea> del estado.
    // Cada vez que se agregue, elimine o complete una tarea, este widget
    // se reconstruirá automáticamente con los datos actualizados.
    final tareas = ref.watch(tareasProvider);

    // Accedemos al TareasNotifier para calcular las pendientes.
    // .notifier permite acceder a los métodos del StateNotifier.
    final notifier = ref.watch(tareasProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        // Color teal verde: identifica la pantalla de Riverpod
        backgroundColor: const Color(0xFF00897B),
        // Mostramos el contador de pendientes en el título.
        title: Text('${AppConstants.appName} · Riverpod'),
        // Mostramos badge con el número de pendientes.
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                // Calculamos cuántas tareas no están completadas.
                '${notifier.cantidadPendientes} pendientes',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Formulario para agregar tarea ────────────────────────────────
          _FormularioAgregar(ref: ref), // Widget interno separado (ver abajo)
          // ── Contador de tareas pendientes ────────────────────────────────
          _ContadorPendientes(cantidad: notifier.cantidadPendientes),

          // ── Lista de tareas ──────────────────────────────────────────────
          Expanded(
            child: tareas.isEmpty
                ? _PantallaVacia() // Mensaje cuando no hay tareas
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: tareas.length, // Total de ítems en la lista
                    itemBuilder: (context, index) {
                      // Accedemos a cada tarea por su índice.
                      final tarea = tareas[index];

                      // TareaItem recibe callbacks — no sabe nada de Riverpod.
                      // Usamos ref.read dentro del callback porque solo queremos
                      // ejecutar la acción, no suscribirnos al estado.
                      return TareaItem(
                        tarea: tarea,

                        // onToggle: alterna completada/pendiente de esta tarea.
                        // ref.read lee el notifier sin crear suscripción.
                        onToggle: () => ref
                            .read(tareasProvider.notifier)
                            .toggleTarea(index),

                        // onEliminar: elimina la tarea en la posición [index].
                        onEliminar: () => ref
                            .read(tareasProvider.notifier)
                            .eliminarTarea(index),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget interno: formulario para agregar una tarea.
//
// Usamos ConsumerStatefulWidget porque necesitamos manejar el
// TextEditingController (estado local del campo de texto) Y acceder a Riverpod.
//
// ConsumerStatefulWidget = StatefulWidget + acceso a "ref" de Riverpod.
// ─────────────────────────────────────────────────────────────────────────────
class _FormularioAgregar extends ConsumerStatefulWidget {
  // ref se pasa como parámetro solo para contexto educativo;
  // en ConsumerStatefulWidget se accede a ref desde el State directamente.
  final WidgetRef ref;

  const _FormularioAgregar({required this.ref});

  @override
  ConsumerState<_FormularioAgregar> createState() => _FormularioAgregarState();
}

class _FormularioAgregarState extends ConsumerState<_FormularioAgregar> {
  // Controlador para leer y limpiar el campo de texto.
  final TextEditingController _controller = TextEditingController();

  // Clave del formulario para usar la validación integrada de Flutter.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    // Siempre libera los controladores al destruir el widget (evita memory leaks).
    _controller.dispose();
    super.dispose();
  }

  /// Valida el campo y llama a agregarTarea en el notifier.
  void _agregar() {
    if (_formKey.currentState!.validate()) {
      // ref.read → usamos read (no watch) porque estamos dentro de un callback.
      // .notifier → accede al TareasNotifier para llamar sus métodos.
      ref.read(tareasProvider.notifier).agregarTarea(_controller.text);

      _controller.clear(); // Limpiamos el campo después de agregar.
      FocusScope.of(context).unfocus(); // Cerramos el teclado.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Row(
          children: [
            // Campo de texto expandido para ocupar todo el espacio disponible.
            Expanded(
              child: TextFormField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: AppConstants.hintNuevaTarea,
                ),
                validator: (value) {
                  // Retorna un mensaje de error si el campo está vacío.
                  if (value == null || value.trim().isEmpty) {
                    return AppConstants.errorTareaVacia;
                  }
                  return null; // null significa "sin error"
                },
                textInputAction:
                    TextInputAction.done, // Botón "listo" en teclado
                onFieldSubmitted: (_) => _agregar(), // Enter también agrega
              ),
            ),
            const SizedBox(width: 12), // Espacio entre campo y botón
            ElevatedButton(
              onPressed: _agregar,
              child: const Text(AppConstants.botonAgregar),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget interno: barra que muestra el contador de pendientes.
// ─────────────────────────────────────────────────────────────────────────────
class _ContadorPendientes extends StatelessWidget {
  final int cantidad;
  const _ContadorPendientes({required this.cantidad});

  @override
  Widget build(BuildContext context) {
    final texto = cantidad == 1
        ? '1 ${AppConstants.tareaPendiente}'
        : '$cantidad ${AppConstants.tareasPendientes}';

    return Container(
      width: double.infinity, // Ocupa todo el ancho disponible
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      // Fondo teal suave — identifica visualmente la pantalla Riverpod
      color: const Color(0xFF00897B).withAlpha(20),
      child: Text(
        texto,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF00897B),
          fontSize: 14,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widget interno: mensaje cuando no hay tareas.
// ─────────────────────────────────────────────────────────────────────────────
class _PantallaVacia extends StatelessWidget {
  const _PantallaVacia();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checklist_rounded, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            AppConstants.sinTareas,
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
