import 'package:flutter_test/flutter_test.dart';
import 'package:letrixa/services/premium_promo.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Regla de la promo: quien se da de alta ANTES del corte (1-ene-2027 00:00 en
// España) es Premium gratis para siempre; quien llega después, no.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el corte es el 1-ene-2027 00:00 hora de España', () {
    expect(PremiumPromo.cutoff, DateTime.utc(2026, 12, 31, 23));
  });

  test('abrir la app con la promo abierta deja la marca de por vida', () async {
    SharedPreferences.setMockInitialValues({});
    await PremiumPromo.init();
    // Hoy (oct-2026) la promo está abierta.
    expect(PremiumPromo.isOpen, isTrue);
    expect(PremiumPromo.grantsPremium, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('promo_lifetime_premium'), isTrue);
  });

  test('alta en el servidor: antes del corte sí, después no', () async {
    SharedPreferences.setMockInitialValues({});
    // Sin init: simula un dispositivo sin marca local.
    PremiumPromo.resetForTest();
    expect(
        await PremiumPromo.markIfJoinedBefore('2027-01-01T00:30:00+01:00'),
        isFalse,
        reason: 'el 1-ene a las 00:30 de España ya es tarde');
    expect(await PremiumPromo.markIfJoinedBefore(null), isFalse);
    expect(await PremiumPromo.markIfJoinedBefore('2026-12-31T23:59:00+01:00'),
        isTrue,
        reason: 'el 31-dic a las 23:59 de España aún cuenta');
  });
}
