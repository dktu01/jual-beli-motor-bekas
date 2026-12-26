import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/auth_gate.dart';
import 'providers/auth_provider.dart';
import 'providers/dealer_provider.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dealerProvider = DealerProvider(DatabaseService());
  final authProvider = AuthProvider(AuthService());
  await Future.wait([
    dealerProvider.initialize(),
    authProvider.initialize(),
  ]);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<DealerProvider>.value(value: dealerProvider),
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ],
      child: const DealerApp(),
    ),
  );
}

class DealerApp extends StatelessWidget {
  const DealerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BIKELY',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AuthGate(),
    );
  }
}
