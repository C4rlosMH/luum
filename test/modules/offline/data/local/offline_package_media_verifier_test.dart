import 'package:flutter_test/flutter_test.dart';

import '../../../../support/offline_media_runner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final fixture in offlineMediaCases) {
    test(fixture['name'] as String, () => runOfflineMediaCase(fixture));
  }
}
