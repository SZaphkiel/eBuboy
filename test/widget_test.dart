import 'package:ebarangay/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('feed shows pinned official advisory first and filters by category',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: EBarangayApp()));
    await tester.pump();

    expect(find.text('PINNED ADVISORY'), findsOneWidget);
    expect(find.text('OFFICIAL'), findsWidgets);
    expect(find.text('Flood warning: Purok 3 and 4 riverside'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Barangay Meeting'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Barangay Assembly — Saturday 9 AM'), findsOneWidget);
    expect(find.text('Flood warning: Purok 3 and 4 riverside'), findsNothing);
  });

  testWidgets('admin can see the status-update action; resident cannot', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: EBarangayApp()));
    await tester.pump();
    expect(find.byTooltip('Update status'), findsNothing);

    await tester.tap(find.text('Resident'));
    await tester.pump();
    expect(find.byTooltip('Update status'), findsWidgets);
  });
}
