// Integration tests for the lost-and-found board, with the real Firebase
// SDKs talking to the Firebase emulators (Auth and Firestore, with the
// security rules of weeks/week10-firebase/firebase/firestore.rules).
//
// Start the emulators first (from the repository root):
//   cd weeks/week10-firebase/firebase
//   firebase emulators:start --only auth,firestore,storage
// Then run on a device or an emulator:
//   flutter test integration_test/lost_found_test.dart -d <device-id> \
//     --dart-define=USE_FIREBASE_EMULATOR=true
// On a physical phone, also pass
//   --dart-define=FIREBASE_EMULATOR_HOST=<your computer's address>

import 'package:campus_companion/app.dart';
import 'package:campus_companion/core/firebase/firebase_bootstrap.dart';
import 'package:campus_companion/core/router/router.dart';
import 'package:campus_companion/features/events/data/events_repository.dart';
import 'package:campus_companion/features/lost_found/presentation/lost_found_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'integration_helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (!useEmulator) {
      throw StateError(
        'Run with --dart-define=USE_FIREBASE_EMULATOR=true: these tests '
        'must never write to a real Firebase project.',
      );
    }
    // The same start-up as main(): Firebase, pointed at the emulators.
    await initialiseFirebase();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    // A new user for every test, signed in, so that tests never depend
    // on each other's accounts.
    final stamp = DateTime.now().millisecondsSinceEpoch;
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: 'test$stamp@example.com',
      password: 'test-password-$stamp',
    );
  });

  tearDown(() async {
    // Deleting the account also signs it out.
    await FirebaseAuth.instance.currentUser?.delete();
  });

  /// Builds the whole app on the board. A second call is a restart: the
  /// new key throws away the old ProviderScope and its providers.
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          // The events API is not part of these tests.
          eventsRepositoryProvider.overrideWithValue(
            InMemoryEventsRepository(delay: Duration.zero),
          ),
          routerProvider.overrideWith(
            (ref) =>
                createRouter(initialLocation: Routes.lostFound, signedIn: true),
          ),
        ],
        child: const CampusCompanionApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Given: shows that the harness works (the emulators answer and the new
  // user is signed in).
  testWidgets('a signed-in user sees the board', (tester) async {
    await launch(tester);
    await pumpUntilFound(tester, find.byType(LostFoundScreen));
    expect(find.byTooltip('New post'), findsOneWidget);
  });

  testWidgets(
    'a signed-in user can create a post and it is saved in Firestore',
    (tester) async {
      final title =
          'Integration test item ${DateTime.now().microsecondsSinceEpoch}';
      const description = 'Left in the library';

      await launch(tester);
      await pumpUntilFound(tester, find.byType(LostFoundScreen));

      try {
        await tester.tap(find.byTooltip('New post'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'What is it?'),
          title,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Where and when? Any details'),
          description,
        );

        await tester.tap(find.byTooltip('Save'));
        await tester.pumpAndSettle();

        final boardPost = find.descendant(
          of: find.byType(LostFoundScreen),
          matching: find.text(title),
        );

        await pumpUntilFound(tester, boardPost);
        expect(boardPost, findsOneWidget);

        final snapshot = await FirebaseFirestore.instance
            .collection('lost_found')
            .where('title', isEqualTo: title)
            .get();

        expect(snapshot.docs, hasLength(1));
        expect(snapshot.docs.single.data()['description'], description);
        expect(
          snapshot.docs.single.data()['authorUid'],
          FirebaseAuth.instance.currentUser!.uid,
        );
      } finally {
        final snapshot = await FirebaseFirestore.instance
            .collection('lost_found')
            .where('title', isEqualTo: title)
            .get();

        for (final doc in snapshot.docs) {
          await doc.reference.delete();
        }
      }
    },
  );
}
