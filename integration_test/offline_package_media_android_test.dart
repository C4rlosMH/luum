import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/offline_media_runner.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final fixture in offlineMediaCases) {
    testWidgets(fixture['name'] as String, (tester) async {
      await tester.runAsync(() => runOfflineMediaCase(fixture));
    });
  }
}
