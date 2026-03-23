import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/tarea_provider.dart';
import 'routes/app_router.dart';

/// Punto de entrada de la aplicación.
///
/// Aquí se configura el [ChangeNotifierProvider] que hace disponible
/// el [TareaProvider] a todos los widgets del árbol.
void main() {
  runApp(const MyApp());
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
