import 'package:flutter_test/flutter_test.dart';
import 'package:luum/app/app.dart';

void main() {
  testWidgets('Lúum inicia correctamente', (tester) async {
    await tester.pumpWidget(const LuumApp());

    expect(find.text('Lúum'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
