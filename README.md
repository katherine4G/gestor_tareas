# Gestor de Tareas (To-Do App)
## Manejo de Estado en Flutter
### Laboratorio — Comparativa entre Provider y Riverpod

---

## 1. Arquitectura del Proyecto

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


## 2. Provider

**Provider** es el paquete de manejo de estado más utilizado en la comunidad Flutter. Fue creado por Remi Rousselet y está oficialmente recomendado por el equipo de Flutter para proyectos pequeños y medianos. Se basa en el concepto de **inyección de dependencias** a través del árbol de widgets.

Provider se apoya en `ChangeNotifier`, una clase de Flutter que permite notificar a los widgets cuando el estado cambia. El flujo es el siguiente:

1. Se crea una clase que extiende `ChangeNotifier`.
2. Esa clase contiene el estado (datos) y los métodos para modificarlo.
3. Al final de cada método que modifica datos, se llama a `notifyListeners()`.
4. Los widgets envueltos en `Consumer` o que usan `context.watch` se reconstruyen automáticamente.

```
Estado cambia → notifyListeners() → Consumer detecta el cambio → Widget se redibuja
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

## 3. Riverpod

**Riverpod** es una evolución de Provider creada también por Remi Rousselet. El nombre es un anagrama de "Provider". Fue diseñado para corregir las limitaciones de Provider: elimina la dependencia del `BuildContext`, mejora la seguridad en tipos y facilita las pruebas automatizadas.

A diferencia de Provider, los providers de Riverpod se declaran como **variables globales** fuera del árbol de widgets, lo que los hace accesibles desde cualquier capa de la aplicación.

Riverpod utiliza `StateNotifier<T>` para manejar un estado inmutable de tipo `T`. El flujo es:

1. Se crea una clase que extiende `StateNotifier<T>`.
2. El estado se actualiza asignando un nuevo valor a `state` (nunca mutando el original).
3. Riverpod detecta automáticamente el cambio y notifica a los widgets.
4. Los widgets que usan `ref.watch` se reconstruyen; los que usan `ref.read` solo ejecutan acciones.

```
state = nuevoValor → Riverpod detecta cambio → ref.watch reconstruye el widget
```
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

## 4. Tabla Comparativa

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

## 5. Conclusiones

**Provider** es la opción recomendada para proyectos pequeños. La velocidad de implementación es mayor, el código es más corto y la curva de aprendizaje es mínima. Para una aplicación de una sola pantalla o con pocos estados como este Gestor de Tareas, Provider cumple perfectamente el objetivo sin introducir complejidad innecesaria.

Mientras que **Riverpod** es claramente superior en proyectos grandes. En aplicaciones con múltiples pantallas, acceso a APIs, autenticación, y múltiples estados relacionados entre sí, la independencia del `BuildContext` y la escalabilidad de Riverpod se vuelven esenciales. El hecho de que los providers sean globales y verificados en tiempo de compilación reduce significativamente los errores en producción.

En este laboratorio, la coexistencia de ambos en el mismo proyecto (posible gracias a `ProviderScope` con `hide ChangeNotifierProvider`) demostró que no son excluyentes, y que una migración gradual de Provider a Riverpod es completamente viable en proyectos reales.

---

*Gestor de Tareas — Laboratorio de Manejo de Estado en Flutter*
