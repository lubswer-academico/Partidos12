import 'package:flutter_test/flutter_test.dart';
import 'package:partidos14/main.dart';

void main() {
  testWidgets('Partidos14 smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    expect(find.text('Partidos de hoy'), findsOneWidget);
  });
}
