import 'package:flutter_test/flutter_test.dart';
import 'package:jual_beli_motor_bekas/app/auth_gate.dart';
import 'package:jual_beli_motor_bekas/main.dart';
import 'package:jual_beli_motor_bekas/providers/auth_provider.dart';
import 'package:jual_beli_motor_bekas/providers/dealer_provider.dart';
import 'package:jual_beli_motor_bekas/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'helpers/fakes.dart';

void main() {
  testWidgets('AuthGate menampilkan login saat tamu dan memvalidasi form kosong', (tester) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthProvider(MemoryAuthStore());
    final dealer = DealerProvider(FakeDealerDatabase());
    await auth.initialize();
    await dealer.initialize();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<DealerProvider>.value(value: dealer),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const AuthGate(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke ruang kerja dealer.'), findsOneWidget);
    expect(find.text('AKSES DEALER'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email kerja wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    expect(auth.status, AuthStatus.guest);
  });

  testWidgets('DealerApp memakai tema gelap dan lokalisasi Indonesia', (tester) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthProvider(MemoryAuthStore());
    final dealer = DealerProvider(FakeDealerDatabase());
    await auth.initialize();
    await dealer.initialize();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>.value(value: auth),
          ChangeNotifierProvider<DealerProvider>.value(value: dealer),
        ],
        child: const DealerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(AuthGate));
    expect(Localizations.localeOf(context), const Locale('id'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Kembali');
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'Batal');
    expect(find.text('Masuk ke ruang kerja dealer.'), findsOneWidget);
  });
}
