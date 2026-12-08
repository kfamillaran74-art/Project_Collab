import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripcircle/main.dart';

void main() {
  Future<void> showWelcome(WidgetTester tester) async {
    await tester.pumpWidget(const TripCircleApp());
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text('Make plans. Make memories.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
  }

  testWidgets('welcome fits a narrow phone viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await showWelcome(tester);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Create an event'), 220);
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome opens a plan with the selected number of days', (
    tester,
  ) async {
    await showWelcome(tester);

    expect(find.text('Make plans.\nMake memories.'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Create an event'), 250);
    await tester.tap(find.text('Create an event'));
    await tester.pumpAndSettle();
    expect(find.text('How many days is your event?'), findsOneWidget);

    await tester.tap(find.byTooltip('Add a day'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Plan the days'));
    await tester.pumpAndSettle();
    expect(find.text('Day 1'), findsOneWidget);
    expect(find.text('Day 2'), findsOneWidget);

    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Museum visit');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.text('Museum visit'), findsOneWidget);
  });
}
