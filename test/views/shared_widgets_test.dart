import 'package:cite_hackathon/views/widgets/place_card.dart';
import 'package:cite_hackathon/views/widgets/state_panels.dart';
import 'package:cite_hackathon/views/widgets/ui_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('UiFormat', () {
    test('formats distances in metres and kilometres', () {
      expect(UiFormat.distance(0.35), '350 m');
      expect(UiFormat.distance(2.345), '2.3 km');
    });

    test('formats the timer clock', () {
      expect(UiFormat.clock(1500), '25:00');
      expect(UiFormat.clock(65), '01:05');
      expect(UiFormat.clock(-5), '00:00');
    });

    test('formats minutes and safe fractions', () {
      expect(UiFormat.minutes(45), '45 min');
      expect(UiFormat.minutes(90), '1h 30m');
      expect(UiFormat.fraction(30, 0), 0);
      expect(UiFormat.fraction(90, 60), 1);
    });
  });

  testWidgets('ErrorPanel shows the message and calls retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      _wrap(
        ErrorPanel(
          title: 'No internet connection',
          message: 'Check your connection and try again.',
          onRetry: () => retried = true,
        ),
      ),
    );

    expect(find.text('No internet connection'), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('EmptyPanel shows its action', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        EmptyPanel(
          title: 'No favourites yet',
          message: 'Save places to see them here.',
          actionLabel: 'Find study places',
          onAction: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.text('Find study places'));
    expect(tapped, isTrue);
  });

  testWidgets('PlaceCard shows details without overflow on a small phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _wrap(
        ListView(
          children: const [
            PlaceCard(
              name:
                  'A very long library name that keeps going and going for testing',
              address: 'Somewhere long street, Block 7, University Town, Peshawar',
              categoryLabel: 'Library',
              categoryIcon: Icons.local_library_outlined,
              distanceText: '350 m',
              rating: 4.4,
              isOpenNow: true,
            ),
          ],
        ),
      ),
    );

    expect(find.text('350 m'), findsOneWidget);
    expect(find.text('Open now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
