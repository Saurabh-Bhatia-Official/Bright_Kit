import 'package:all_in_one_toolbox/app.dart';
import 'package:all_in_one_toolbox/core/database/app_repository.dart';
import 'package:all_in_one_toolbox/core/state/app_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Splash screen displays logo and transitions to Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(InMemoryToolboxRepository()),
          useMockHardwareProvider.overrideWith(() => _AlwaysMockHardware()),
        ],
        child: const AllInOneToolboxApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
    expect(find.textContaining('95 tools'), findsOneWidget);

    // Advance past the 1400ms splash duration and fade transition
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.text('Run Full Check'), findsOneWidget);
  });

  testWidgets('Home loads tool catalogue, searches, and switches categories',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(InMemoryToolboxRepository()),
          useMockHardwareProvider.overrideWith(() => _AlwaysMockHardware()),
        ],
        child: const AllInOneToolboxApp(showSplash: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains('Bright Kit'),
      ),
      findsWidgets,
    );
    expect(find.textContaining('ad-light', findRichText: true), findsNothing);
    expect(find.text('Run Full Check'), findsOneWidget);
    expect(find.text('Calculators'), findsWidgets);
    expect(find.text('Converters'), findsWidgets);

    // Search for GST calculator
    await tester.enterText(find.byType(SearchBar), 'gst');
    await tester.pumpAndSettle();
    expect(find.text('GST Calculator'), findsOneWidget);
  });
}

class _AlwaysMockHardware extends UseMockHardwareNotifier {
  @override
  bool build() => true;
}
