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

  testWidgets('live alert stays on top while the feed filters by category', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const ProviderScope(child: EBarangayApp()));
    await tester.pump();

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

  testWidgets('admin can see the status-update action; resident cannot', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const ProviderScope(child: EBarangayApp()));
    await tester.pump();
    expect(find.byTooltip('Update status'), findsNothing);

    await tester.tap(find.text('Resident'));
    await tester.pump();
    expect(find.byTooltip('Update status'), findsWidgets);
  });
}
