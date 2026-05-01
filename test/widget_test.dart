import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mesc_ai_prep/main.dart';
import 'package:mesc_ai_prep/utils/constants.dart';
import 'package:mesc_ai_prep/utils/strings_ru.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Login screen renders app title', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MescBootstrap(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text(kAppTitle), findsOneWidget);
    expect(find.text(Ru.signIn), findsOneWidget);
  });
}
