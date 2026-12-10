import 'package:integration_test/integration_test.dart';

import '../test/support/strict_zip_cases.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerStrictZipCases(device: true);
}
