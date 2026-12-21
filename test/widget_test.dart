import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/main.dart';
import 'package:spotlight/screens/firebase_check_screen.dart';
import 'package:spotlight/services/health_service.dart';

/// Gerçek Firebase'e bağlanmadan ekranı test etmek için sahte servis.
class FakeHealthService implements HealthService {
  FakeHealthService({this.shouldFail = false});

  final bool shouldFail;

  @override
  Future<int> countRoles() async {
    if (shouldFail) throw Exception('ağ hatası');
    return 6;
  }

  @override
  Future<bool> isUsersCollectionProtected() async => true;
}

void main() {
  testWidgets('Bağlantı başarılıysa sonuç gösterilir', (tester) async {
    await tester.pumpWidget(
      SpotLightApp(home: FirebaseCheckScreen(service: FakeHealthService())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Firebase bağlantısı başarılı'), findsOneWidget);
    expect(find.text('roles koleksiyonunda 6 kayıt var.'), findsOneWidget);
  });

  testWidgets('Bağlantı hatasında tekrar dene butonu gösterilir', (tester) async {
    await tester.pumpWidget(
      SpotLightApp(
        home: FirebaseCheckScreen(
          service: FakeHealthService(shouldFail: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tekrar dene'), findsOneWidget);
  });
}