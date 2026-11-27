import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shikayat/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('language screen speaks the choice in Hindi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: ShikayatApp()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('अपनी भाषा चुनिए'), findsOneWidget);
    expect(find.text('हिंदी'), findsOneWidget);
    expect(find.text('आगे बढ़ें'), findsOneWidget);
  });
}
