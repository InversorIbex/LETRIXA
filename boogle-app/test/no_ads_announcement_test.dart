import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:letrixa/utils/app_localizations.dart';
import 'package:letrixa/widgets/no_ads_announcement.dart';
import 'package:shared_preferences/shared_preferences.dart';

// El anuncio de "Publicidad eliminada + Premium gratis" debe caber sin
// desbordar en un móvil pequeño, en los idiomas de textos más largos, y
// salir una sola vez.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpHost(WidgetTester tester, Locale locale, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: locale,
      supportedLocales: [locale],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => NoAdsAnnouncement.maybeShow(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    // El delegate lee el JSON del bundle con E/S real: hay que dejarle salir
    // del reloj falso de testWidgets para que termine.
    for (var i = 0; i < 200 && find.text('open').evaluate().isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
  }

  for (final locale in const [Locale('es'), Locale('de'), Locale('pt', 'BR')]) {
    testWidgets('se ve entero y sin desbordes en $locale', (tester) async {
      await pumpHost(tester, locale, const Size(360, 640));
      await tester.tap(find.text('open'));
      // La animación del aura es infinita: avanzamos tiempo en vez de settle.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
      expect(find.byType(NoAdsAnnouncement), findsOneWidget);
      expect(find.byIcon(Icons.workspace_premium_rounded), findsOneWidget);
    });
  }

  testWidgets('solo se muestra una vez', (tester) async {
    // Otro idioma que los de arriba: rootBundle cachea la carga del JSON en la
    // zona del test anterior y aquí no terminaría nunca.
    await pumpHost(tester, const Locale('it'), const Size(400, 800));
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Si gioca!'));
    // Transición de salida: varios frames hasta que la ruta se retira.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(NoAdsAnnouncement), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NoAdsAnnouncement), findsNothing);
  });
}
