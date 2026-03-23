# Gestor de Tareas (To-Do App)
## Manejo de Estado en Flutter
### Laboratorio — Comparativa entre Provider y Riverpod

---

## 1. Introducción

### ¿Qué es el manejo de estado en Flutter?

En Flutter, el **estado** es toda la información que puede cambiar durante la ejecución de una aplicación y que afecta directamente la interfaz de usuario. Por ejemplo: la lista de tareas mostrada en pantalla, si un checkbox está marcado o no, o el contador de tareas pendientes — todo eso es "estado".

El **manejo de estado** es la forma en que organizamos, almacenamos y actualizamos esa información, asegurándonos de que los widgets (elementos visuales) se redibuje automáticamente cuando los datos cambian.

### ¿Por qué es importante?

Flutter reconstruye los widgets cada vez que detecta un cambio. Sin una estrategia de manejo de estado adecuada, la aplicación puede volverse ineficiente, difícil de mantener o propensa a errores. Una buena estrategia garantiza:

- **Separación de responsabilidades**: la lógica no vive mezclada con la interfaz.
- **Reactividad**: los widgets se actualizan solos cuando los datos cambian.
- **Escalabilidad**: el código puede crecer sin volverse caótico.
- **Mantenibilidad**: es más fácil encontrar y corregir errores.

### ¿Qué se realizó en este laboratorio?

Se desarrolló una aplicación **Gestor de Tareas (To-Do App)** con funcionalidades de agregar, completar y eliminar tareas. La misma aplicación fue implementada **dos veces**, usando dos herramientas de manejo de estado distintas:

1. **Provider** — usando `ChangeNotifier`.
2. **Riverpod** — usando `StateNotifier` con `StateNotifierProvider`.

El objetivo fue contrastar ambos enfoques, comprender sus diferencias y evaluar cuál se adapta mejor a distintos escenarios de desarrollo.

---

## 2. Arquitectura del Proyecto

El proyecto siguió una **arquitectura limpia y escalable**, separando claramente las responsabilidades de cada capa:

```
lib/
 ├── main.dart                  → Punto de entrada, configuración global
 ├── core/
 │    ├── constants/            → Textos y etiquetas centralizados
 │    ├── theme/                → Tema visual (colores, estilos)
 │    ├── utils/                → Validaciones reutilizables
 │    └── error/                → Manejo de errores
 ├── models/
 │    └── tarea.dart            → Modelo de datos de una tarea
 ├── provider/
 │    └── tarea_provider.dart   → Lógica con ChangeNotifier (Provider)
 ├── riverpod/
 │    └── tarea_riverpod.dart   → Lógica con StateNotifier (Riverpod)
 ├── services/
 │    └── tarea_service.dart    → Operaciones de negocio
 ├── screens/
 │    ├── home/
 │    │    └── home_screen.dart         → UI de la versión Provider
 │    └── riverpod/
 │         └── home_riverpod_screen.dart → UI de la versión Riverpod
 ├── widgets/
 │    └── common/
 │         └── tarea_item.dart  → Widget reutilizable por tarea
 └── routes/
      └── app_router.dart       → Rutas nombradas
```

### Modelo de datos

El modelo `Tarea` es compartido por ambas implementaciones:

```dart
class Tarea {
  final String id;
  final String titulo;
  final bool completada;

  Tarea({required this.id, required this.titulo, this.completada = false});

  Tarea copyWith({String? id, String? titulo, bool? completada}) {
    return Tarea(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      completada: completada ?? this.completada,
    );
  }
}
```

El método `copyWith()` permite crear una copia modificada del objeto sin mutar el original, siguiendo el principio de **inmutabilidad**.

---

## 3. Implementación con Provider

### ¿Qué es Provider?

**Provider** es el paquete de manejo de estado más utilizado en la comunidad Flutter. Fue creado por Remi Rousselet y está oficialmente recomendado por el equipo de Flutter para proyectos pequeños y medianos. Se basa en el concepto de **inyección de dependencias** a través del árbol de widgets.

### ¿Cómo funciona?

Provider se apoya en `ChangeNotifier`, una clase de Flutter que permite notificar a los widgets cuando el estado cambia. El flujo es el siguiente:

1. Se crea una clase que extiende `ChangeNotifier`.
2. Esa clase contiene el estado (datos) y los métodos para modificarlo.
3. Al final de cada método que modifica datos, se llama a `notifyListeners()`.
4. Los widgets envueltos en `Consumer` o que usan `context.watch` se reconstruyen automáticamente.

```
Estado cambia → notifyListeners() → Consumer detecta el cambio → Widget se redibuja
```

### Implementación en el proyecto

La clase `TareaProvider` centraliza toda la lógica de las tareas:

```dart
class TareaProvider extends ChangeNotifier {
  List<Tarea> _tareas = [];

  List<Tarea> get tareas => List.unmodifiable(_tareas);
  int get cantidadPendientes => _tareas.where((t) => !t.completada).length;

  void agregarTarea(String titulo) {
    _tareas.add(Tarea(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: titulo.trim(),
    ));
    notifyListeners(); // Notifica a los widgets suscritos
  }

  void toggleTarea(String id) {
    final index = _tareas.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tareas[index] = _tareas[index].copyWith(
        completada: !_tareas[index].completada,
      );
      notifyListeners();
    }
  }

  void eliminarTarea(String id) {
    _tareas.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
```

En `main.dart`, el provider se inyecta en el árbol de widgets con `ChangeNotifierProvider`:

```dart
ChangeNotifierProvider(
  create: (_) => TareaProvider(),
  child: MaterialApp(...),
)
```

En la pantalla, el widget `Consumer` escucha los cambios:

```dart
Consumer<TareaProvider>(
  builder: (context, provider, child) {
    return ListView.builder(
      itemCount: provider.tareas.length,
      itemBuilder: (context, index) => TareaItem(
        tarea: provider.tareas[index],
        onToggle: () => provider.toggleTarea(provider.tareas[index].id),
        onEliminar: () => provider.eliminarTarea(provider.tareas[index].id),
      ),
    );
  },
)
```

### Ventajas de Provider

- Fácil de aprender para estudiantes que conocen Flutter básico.
- Muy bien documentado y con gran comunidad de soporte.
- Integración natural con el árbol de widgets de Flutter.
- Menor cantidad de código inicial para proyectos simples.
- Recomendado oficialmente por el equipo de Flutter.

### Desventajas de Provider

- Depende del `BuildContext` para acceder al estado, lo que puede dificultar el acceso desde capas fuera de la UI.
- En aplicaciones grandes, el árbol de `ChangeNotifierProvider` puede volverse difícil de gestionar.
- Requiere llamar `notifyListeners()` manualmente, lo que puede olvidarse.
- Menor seguridad en tipos comparado con Riverpod.
- Las pruebas unitarias son más complejas por la dependencia del contexto.

---

## 4. Implementación con Riverpod

### ¿Qué es Riverpod?

**Riverpod** es una evolución de Provider creada también por Remi Rousselet. El nombre es un anagrama de "Provider". Fue diseñado para corregir las limitaciones de Provider: elimina la dependencia del `BuildContext`, mejora la seguridad en tipos y facilita las pruebas automatizadas.

A diferencia de Provider, los providers de Riverpod se declaran como **variables globales** fuera del árbol de widgets, lo que los hace accesibles desde cualquier capa de la aplicación.

### ¿Cómo funciona?

Riverpod utiliza `StateNotifier<T>` para manejar un estado inmutable de tipo `T`. El flujo es:

1. Se crea una clase que extiende `StateNotifier<T>`.
2. El estado se actualiza asignando un nuevo valor a `state` (nunca mutando el original).
3. Riverpod detecta automáticamente el cambio y notifica a los widgets.
4. Los widgets que usan `ref.watch` se reconstruyen; los que usan `ref.read` solo ejecutan acciones.

```
state = nuevoValor → Riverpod detecta cambio → ref.watch reconstruye el widget
```

### ¿Qué es StateNotifier?

`StateNotifier<T>` es una clase de Riverpod que maneja un estado **inmutable**. La regla fundamental es que el estado nunca debe modificarse directamente; siempre debe reemplazarse por un nuevo objeto:

```dart
// ❌ INCORRECTO — muta la lista original
state.add(nuevaTarea);

// ✅ CORRECTO — crea una nueva lista
state = [...state, nuevaTarea];
```

Esta inmutabilidad garantiza que Riverpod detecte los cambios y actualice la interfaz de forma confiable.

### Implementación en el proyecto

El archivo `tarea_riverpod.dart` contiene el `StateNotifier` y el provider global:

```dart
class TareasNotifier extends StateNotifier<List<Tarea>> {
  TareasNotifier() : super([]); // Estado inicial: lista vacía

  void agregarTarea(String titulo) {
    final nuevaTarea = Tarea(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: titulo.trim(),
    );
    state = [...state, nuevaTarea]; // Nueva lista con la tarea agregada
  }

  void eliminarTarea(int index) {
    state = state
        .where((t) => state.indexOf(t) != index)
        .toList();
  }

  void toggleTarea(int index) {
    state = state.indexed.map((par) {
      final i = par.$1;
      final tarea = par.$2;
      return i == index ? tarea.copyWith(completada: !tarea.completada) : tarea;
    }).toList();
  }

  int get cantidadPendientes =>
      state.where((t) => !t.completada).length;
}

// Provider global accesible desde cualquier archivo
final tareasProvider = StateNotifierProvider<TareasNotifier, List<Tarea>>(
  (ref) => TareasNotifier(),
);
```

En `main.dart`, `ProviderScope` envuelve toda la aplicación:

```dart
runApp(
  ProviderScope(  // Contenedor global de Riverpod
    child: MyApp(),
  ),
);
```

En la pantalla, se usa `ConsumerWidget` con `ref`:

```dart
class HomeRiverpodScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch → suscribe el widget para reconstruirse cuando cambia la lista
    final tareas = ref.watch(tareasProvider);

    return ListView.builder(
      itemCount: tareas.length,
      itemBuilder: (context, index) => TareaItem(
        tarea: tareas[index],
        // ref.read → solo ejecuta la acción, sin suscribirse
        onToggle: () => ref.read(tareasProvider.notifier).toggleTarea(index),
        onEliminar: () => ref.read(tareasProvider.notifier).eliminarTarea(index),
      ),
    );
  }
}
```

### `ref.watch` vs `ref.read`

| | `ref.watch` | `ref.read` |
|---|---|---|
| **¿Cuándo usar?** | Dentro del método `build()` | Dentro de callbacks (`onPressed`, etc.) |
| **¿Suscribe al estado?** | Sí — el widget se reconstruye cuando cambia | No — lectura única sin suscripción |
| **Propósito** | Mostrar datos en pantalla | Ejecutar acciones (agregar, eliminar) |

### Ventajas de Riverpod

- No depende del `BuildContext` para acceder al estado.
- Estado inmutable: menos errores por mutaciones accidentales.
- Mayor seguridad en tipos en tiempo de compilación.
- Más fácil de probar con pruebas unitarias.
- Escalable para proyectos grandes o con múltiples capas.
- Los providers globales son reutilizables en cualquier parte de la app.

### Desventajas de Riverpod

- Curva de aprendizaje más pronunciada para principiantes.
- Requiere entender conceptos adicionales (`ref`, `ProviderScope`, `StateNotifier`).
- Más código inicial comparado con Provider para funcionalidades simples.
- La comunidad, aunque creciente, es menor que la de Provider.

---

## 5. Tabla Comparativa

| Criterio | Provider | Riverpod |
|---|---|---|
| **Complejidad inicial** | Baja. Con pocas líneas se tiene un `ChangeNotifier` funcional. Ideal para empezar. | Media-alta. Requiere entender `StateNotifier`, `ProviderScope` y el objeto `ref`. |
| **Escalabilidad** | Limitada en aplicaciones grandes. El árbol de providers puede volverse complejo y difícil de rastrear. | Alta. Los providers globales e independientes del árbol facilitan el crecimiento del proyecto. |
| **Facilidad de uso** | Alta para principiantes. La sintaxis con `Consumer` y `context.watch` es intuitiva. | Moderada. Una vez comprendido `ref.watch` y `ref.read`, el código resulta claro y predecible. |
| **Reutilización** | Media. El estado está ligado al árbol de widgets, lo que puede dificultar su acceso desde capas de servicio o lógica pura. | Alta. Al ser global, el estado es accesible desde cualquier capa sin pasar contexto. |
| **Curva de aprendizaje** | Suave. Se aprende rápido si ya se conocen los conceptos básicos de Flutter. | Pronunciada al inicio. Pero una vez dominado, el código es más robusto y predecible. |
| **Seguridad en tipos** | Moderada. El acceso con `context.read<T>()` puede fallar en tiempo de ejecución si el provider no está disponible. | Alta. Los errores se detectan en tiempo de compilación, evitando fallos en producción. |
| **Pruebas unitarias** | Difícil. La dependencia del `BuildContext` complica las pruebas fuera de la UI. | Fácil. Se puede instanciar y probar el `StateNotifier` de forma independiente. |
| **Madurez del ecosistema** | Muy maduro. Gran cantidad de recursos, tutoriales y soluciones disponibles. | En crecimiento. Documentación oficial sólida, pero comunidad aún menor que Provider. |

---

## 6. Conclusiones Técnicas

### Provider vs Riverpod: ¿Cuál elegir?

Tras implementar la misma aplicación con ambas herramientas, se pueden extraer las siguientes conclusiones:

### Para proyectos pequeños

**Provider** es la opción recomendada. La velocidad de implementación es mayor, el código es más corto y la curva de aprendizaje es mínima. Para una aplicación de una sola pantalla o con pocos estados como este Gestor de Tareas, Provider cumple perfectamente el objetivo sin introducir complejidad innecesaria.

### Para proyectos grandes

**Riverpod** es claramente superior. En aplicaciones con múltiples pantallas, acceso a APIs, autenticación, y múltiples estados relacionados entre sí, la independencia del `BuildContext` y la escalabilidad de Riverpod se vuelven esenciales. El hecho de que los providers sean globales y verificados en tiempo de compilación reduce significativamente los errores en producción.

### ¿Cuál fue más fácil de implementar?

**Provider** fue más fácil de implementar inicialmente. La estructura de `ChangeNotifier` es directa: se declara la clase, se agregan los métodos y se llama `notifyListeners()`. En cambio, Riverpod requirió entender la inmutabilidad del estado, la diferencia entre `ref.watch` y `ref.read`, y la configuración de `ProviderScope`.

### ¿Cuál tiene mejor escalabilidad?

**Riverpod**, sin duda. Al no depender del árbol de widgets, los providers pueden ser accedidos desde servicios, repositorios o capas de datos sin necesidad de pasar el `BuildContext` como parámetro. Esto facilita enormemente la arquitectura limpia en aplicaciones complejas.

### Opinión técnica

Ambas herramientas son válidas y tienen su lugar en el ecosistema Flutter. La elección depende del contexto del proyecto:

> **Provider** es ideal para aprender manejo de estado, para proyectos pequeños o para equipos que buscan simplicidad. Es el punto de partida natural para cualquier desarrollador Flutter.

> **Riverpod** es la evolución lógica. Una vez que se comprenden sus fundamentos, ofrece un código más robusto, predecible y fácil de mantener a largo plazo. Es la opción preferida para proyectos profesionales y de escala media a grande.

En este laboratorio, la coexistencia de ambos en el mismo proyecto (posible gracias a `ProviderScope` con `hide ChangeNotifierProvider`) demostró que no son excluyentes, y que una migración gradual de Provider a Riverpod es completamente viable en proyectos reales.

---

*Gestor de Tareas — Laboratorio de Manejo de Estado en Flutter*
