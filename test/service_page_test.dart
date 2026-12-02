import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab7/pages/service_page.dart';
import 'package:lab7/theme/app_theme.dart';

import 'memory_service_store.dart';

void main() {
  late MockFirebaseAuth auth;
  late MemoryServiceStore store;

  setUp(() {
    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', email: 'ada@harborline.app'),
    );
    store = MemoryServiceStore();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ServicePage(auth: auth, store: store),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('starts empty', (tester) async {
    await pumpPage(tester);
    expect(find.text('No services yet'), findsOneWidget);
    expect(find.text('Signed in as ada@harborline.app'), findsOneWidget);
  });

  testWidgets('adds, edits, and deletes a service', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Logo design');
    await tester.enterText(find.byType(TextField).at(1), 'A mark for the cafe');
    await tester.tap(find.widgetWithText(FilledButton, 'Add service'));
    await tester.pumpAndSettle();

    expect(find.text('Logo design'), findsOneWidget);
    expect(find.text('A mark for the cafe'), findsOneWidget);
    expect(find.text('Service added.'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Logo refresh');
    await tester.tap(find.widgetWithText(FilledButton, 'Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Logo refresh'), findsOneWidget);
    expect(find.text('Logo design'), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this service?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Logo refresh'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete service'));
    await tester.pumpAndSettle();

    expect(find.text('No services yet'), findsOneWidget);
    expect(find.text('Service deleted.'), findsOneWidget);
  });

  testWidgets('requires a title before saving', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add service'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Add service'), findsWidgets);
  });

  testWidgets('wide services header lays out', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildHarborlineTheme(),
        home: ServicePage(auth: auth, store: store),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Add service'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('Signed in as ada@harborline.app'), findsOneWidget);
  });

  testWidgets('logout returns home and clears the stack', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('New User Account'), findsOneWidget);
    expect(find.text('Services'), findsNothing);
    expect(auth.currentUser, isNull);
  });
}
