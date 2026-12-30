@Tags(['golden'])
library;

import 'package:campus_companion/core/theme/app_theme.dart';
import 'package:campus_companion/features/events/domain/event.dart';
import 'package:campus_companion/features/events/presentation/event_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final event = Event(
    id: 'golden-test-event',
    title: 'Flutter Development Workshop',
    start: DateTime(2026, 5, 15, 14, 30),
    venue: Venue.mainCampus,
    description: 'Learn how to build mobile applications with Flutter.',
    isFree: true,
  );

  Widget page(Widget child, {double width = 360, ThemeData? theme}) {
    return MaterialApp(
      theme: theme ?? AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
  }

  testWidgets('event card, light theme', (tester) async {
    await tester.pumpWidget(page(EventCard(event: event)));

    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_light.png'),
    );
  });

  testWidgets('event card, dark theme', (tester) async {
    await tester.pumpWidget(
      page(EventCard(event: event), theme: AppTheme.dark),
    );

    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_dark.png'),
    );
  });

  testWidgets('event card, long title at 320 px', (tester) async {
    final longTitleEvent = event.copyWith(
      title:
          'A Very Long Campus Event Title That Should Wrap Across '
          'Multiple Lines and May Be Truncated',
    );

    await tester.pumpWidget(page(EventCard(event: longTitleEvent), width: 320));

    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_long_title.png'),
    );
  });

  testWidgets('event card, text 1.6 times larger', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: page(EventCard(event: event)),
      ),
    );

    await expectLater(
      find.byType(EventCard),
      matchesGoldenFile('images/event_card_large_text.png'),
    );
  });
}
