import 'package:ebarangay/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Phone-sized viewport so the first few cards are built.
  void usePhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpApp(WidgetTester tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const ProviderScope(child: EBarangayApp()));
    await tester.pump();
  }

  Future<void> openProfile(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open profile'));
    await tester.pumpAndSettle();
  }

  testWidgets('live alert stays on top while the feed filters by category', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('LIVE ADVISORY'), findsOneWidget);
    expect(find.text('Flood warning: Purok 3 and 4 riverside'), findsOneWidget);
    expect(find.text('Large pothole on Mabini St.'), findsOneWidget);

    await tester.tap(find.text('Meeting'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Barangay Assembly — Saturday 9 AM'), findsOneWidget);
    expect(find.text('Official'), findsWidgets);
    expect(find.text('Large pothole on Mabini St.'), findsNothing);
    expect(find.text('Flood warning: Purok 3 and 4 riverside'), findsOneWidget);
  });

  testWidgets('profile shows my reports and stats', (tester) async {
    await pumpApp(tester);
    await openProfile(tester);

    expect(find.text('Maria Santos'), findsOneWidget);
    expect(find.text('Verified Resident'), findsOneWidget);
    expect(find.text('My reports'), findsOneWidget);
    expect(find.text('Large pothole on Mabini St.'), findsOneWidget);
    expect(find.text('Stray dogs near the elementary school'), findsOneWidget);
    expect(find.text('50'), findsOneWidget); // 31 + 19 upvotes
  });

  testWidgets('editing the profile updates the name', (tester) async {
    await pumpApp(tester);
    await openProfile(tester);

    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Maria Santos'),
      'Maria Reyes',
    );
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Maria Reyes'), findsOneWidget);
  });

  testWidgets('official view adds tools and status-update action', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byTooltip('Update status'), findsNothing);

    await openProfile(tester);
    expect(find.text('Official tools'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('View as barangay official'),
      300,
    );
    await tester.tap(find.text('View as barangay official'));
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(CustomScrollView).last,
      const Offset(0, 3000),
      3000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Barangay Kagawad'), findsOneWidget);
    expect(find.text('Official tools'), findsOneWidget);

    await tester.pageBack();
    // The LIVE dot pulses forever, so pump a fixed time instead of settling.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byTooltip('Update status'), findsWidgets);
  });
}
