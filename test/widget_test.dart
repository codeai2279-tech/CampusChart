import 'package:campus_chart/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard shows study overview and demo status', (tester) async {
    await tester.pumpWidget(const CampusChartApp());

    expect(find.text('Good afternoon, Alex'), findsOneWidget);
    expect(find.text('Your week at a glance'), findsOneWidget);
    expect(find.text('DEMO MODE'), findsOneWidget);
  });

  testWidgets('task list can be opened from mobile navigation', (tester) async {
    await tester.pumpWidget(const CampusChartApp());
    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();

    expect(find.text('Your tasks'), findsOneWidget);
    expect(find.text('Read chapter 8: Memory'), findsOneWidget);
  });

  testWidgets('task completion updates in the local demo state', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusChartApp());
    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();

    final taskCheckbox = find.byKey(const ValueKey('task-toggle-psy-reading'));
    expect(tester.widget<Checkbox>(taskCheckbox).value, isFalse);

    await tester.tap(taskCheckbox);
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(taskCheckbox).value, isTrue);
  });

  testWidgets('profile explains Supabase setup when not configured', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusChartApp());
    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile & privacy').last);
    await tester.pumpAndSettle();

    expect(find.text('Supabase account & sync'), findsOneWidget);
    expect(find.textContaining('Supabase is not configured.'), findsOneWidget);
  });

  testWidgets('desktop layout uses sidebar navigation', (tester) async {
    tester.view.physicalSize = const Size(1280, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CampusChartApp());

    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.text('Study groups').last);
    await tester.pumpAndSettle();

    expect(find.text('Groups are a local preview'), findsOneWidget);
  });
}
