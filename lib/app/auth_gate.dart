import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/app_logo.dart';
import 'app_shell.dart';

/// Gerbang deklaratif: menentukan layar berdasarkan status autentikasi.
///
/// - [AuthStatus.restoring] → splash singkat saat sesi dipulihkan.
/// - [AuthStatus.guest] → [LoginScreen].
/// - [AuthStatus.authenticated] → [AppShell].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().status;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: switch (status) {
        AuthStatus.restoring => const _SplashScreen(key: ValueKey('splash')),
        AuthStatus.guest => const LoginScreen(key: ValueKey('login')),
        AuthStatus.authenticated => const AppShell(key: ValueKey('shell')),
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BikelyLogo(size: 34),
            const SizedBox(height: AppSpacing.xxl),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Menyiapkan ruang kerja dealer...',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
