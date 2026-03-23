import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';

/// Define las rutas nombradas de la aplicación.
///
/// Centralizar las rutas aquí permite navegar de forma segura
/// sin escribir strings sueltos en toda la app.
class AppRouter {
  // Nombre de cada ruta
  static const String home = '/';

  /// Mapa de rutas que se pasa al [MaterialApp].
  static Map<String, WidgetBuilder> get routes => {
    home: (context) => const HomeScreen(),
  };

  /// Genera una ruta de forma dinámica si no está en el mapa.
  /// Útil para manejar rutas desconocidas (404).
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(builder: (context) => const HomeScreen());
  }

  /// Pantalla que se muestra si la ruta no existe.
  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Página no encontrada')),
        body: const Center(child: Text('404 - Ruta no encontrada')),
      ),
    );
  }
}
