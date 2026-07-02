// This is a basic Flutter widget test for PashudrishtiApp.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:pashudrishti/state/app_state.dart';
import 'package:pashudrishti/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => AppState(),
        child: const PashudrishtiApp(),
      ),
    );

    // Verify that the title is present in the app bar.
    expect(find.text('Pashudrishti'), findsOneWidget);
  });
}
