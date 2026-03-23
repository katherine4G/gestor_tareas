import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ProviderScope es el widget raíz requerido por Riverpod.
// Debe envolver TODA la app para que los providers de Riverpod funcionen.
// Similar a cómo ChangeNotifierProvider envuelve la app en Provider.
//
// "hide ChangeNotifierProvider" evita un conflicto de nombres:
// tanto flutter_riverpod como provider exportan ChangeNotifierProvider.
// Con "hide" le decimos a Dart: "usa la de flutter_riverpod para todo
// EXCEPTO ChangeNotifierProvider, que la tomamos del paquete provider".
import 'package:flutter_riverpod/flutter_riverpod.dart'
    hide ChangeNotifierProvider;

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'provider/tarea_provider.dart';
import 'routes/app_router.dart';

/// Punto de entrada de la aplicación.
///
/// Aquí se configura el [ChangeNotifierProvider] que hace disponible
/// el [TareaProvider] a todos los widgets del árbol.
void main() {
  // ProviderScope inicializa el contenedor de Riverpod.
  // Todos los StateNotifierProvider declarados globalmente viven aquí.
  //
  // ¿Cómo conviven Provider y Riverpod?
  //   - ProviderScope (Riverpod) envuelve todo — es el contenedor externo.
  //   - ChangeNotifierProvider (Provider) va dentro del árbol de widgets.
  //   - Son sistemas independientes: cada uno maneja sus propios providers.
  //   - No interfieren entre sí; Flutter los utiliza de forma paralela.
  runApp(
    const ProviderScope(
      child: MyApp(), // MyApp ya tiene ChangeNotifierProvider adentro
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ChangeNotifierProvider inyecta TareaProvider en el árbol de widgets.
    // Cualquier widget descendiente puede acceder a él con context.watch / context.read.
    return ChangeNotifierProvider(
      create: (_) => TareaProvider(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false, // Oculta el banner de debug
        theme: AppTheme.lightTheme,
        initialRoute: AppRouter.home,
        routes: AppRouter.routes,
        onUnknownRoute: AppRouter.onUnknownRoute,
      ),
    );
  }
}
