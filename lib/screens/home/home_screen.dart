import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../provider/tarea_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/common/tarea_item.dart';

/// Pantalla principal de la aplicación.
///
/// Muestra:
/// - Un campo de texto para escribir nuevas tareas.
/// - Un botón para agregarlas.
/// - El contador de tareas pendientes.
/// - La lista completa de tareas usando [TareaItem].
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Controlador para leer y limpiar el campo de texto
  final TextEditingController _controller = TextEditingController();

  // Clave del formulario para validaciones
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    // Liberar el controlador cuando el widget se destruye (evita memory leaks)
    _controller.dispose();
    super.dispose();
  }

  /// Valida el campo y agrega la tarea al provider.
  void _agregarTarea(TareaProvider provider) {
    if (_formKey.currentState!.validate()) {
      provider.agregarTarea(_controller.text);
      _controller.clear(); // Limpia el campo después de agregar
      FocusScope.of(context).unfocus(); // Cierra el teclado
    }
  }

  @override
  Widget build(BuildContext context) {
    // Consumer escucha los cambios del TareaProvider y reconstruye cuando sea necesario
    return Consumer<TareaProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            // Color morado: identifica la pantalla de Provider
            backgroundColor: const Color(0xFF6C63FF),
            title: const Text('${AppConstants.appName} · Provider'),
            // Botón en la barra superior para ir a la pantalla Riverpod.
            actions: [
              TextButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRouter.homeRiverpod),
                icon: const Icon(Icons.swap_horiz, color: Colors.white),
                label: const Text(
                  'Riverpod',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // ── Formulario para agregar tarea ──────────────────────────────
              _buildFormularioAgregar(provider),

              // ── Contador de tareas pendientes ──────────────────────────────
              _buildContador(provider.cantidadPendientes),

              // ── Lista de tareas ────────────────────────────────────────────
              Expanded(child: _buildListaTareas(provider)),
            ],
          ),
        );
      },
    );
  }

  /// Construye el área de entrada de texto y botón de agregar.
  Widget _buildFormularioAgregar(TareaProvider provider) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Row(
          children: [
            // Campo de texto
            Expanded(
              child: TextFormField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: AppConstants.hintNuevaTarea,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return AppConstants.errorTareaVacia;
                  }
                  return null;
                },
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _agregarTarea(provider),
              ),
            ),
            const SizedBox(width: 12),
            // Botón de agregar
            ElevatedButton(
              onPressed: () => _agregarTarea(provider),
              child: const Text(AppConstants.botonAgregar),
            ),
          ],
        ),
      ),
    );
  }

  /// Construye la barra que muestra cuántas tareas están pendientes.
  Widget _buildContador(int cantidad) {
    final texto = cantidad == 1
        ? '1 ${AppConstants.tareaPendiente}'
        : '$cantidad ${AppConstants.tareasPendientes}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      // Fondo morado suave — identifica visualmente la pantalla Provider
      color: const Color(0xFF6C63FF).withAlpha(20),
      child: Text(
        texto,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF6C63FF),
          fontSize: 14,
        ),
      ),
    );
  }

  /// Construye la lista de tareas o un mensaje si está vacía.
  Widget _buildListaTareas(TareaProvider provider) {
    if (provider.tareas.isEmpty) {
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

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: provider.tareas.length,
      itemBuilder: (context, index) {
        final tarea = provider.tareas[index];

        // TareaItem es el widget reutilizable para cada tarea
        return TareaItem(
          tarea: tarea,
          onToggle: () => provider.toggleTarea(tarea.id),
          onEliminar: () => provider.eliminarTarea(tarea.id),
        );
      },
    );
  }
}
