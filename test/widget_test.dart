import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight/main.dart';

void main() {
  testWidgets('Uygulama açılış metnini gösterir', (tester) async {
    await tester.pumpWidget(const SpotLightApp());
    expect(find.textContaining('SpotLight'), findsOneWidget);
  });
}