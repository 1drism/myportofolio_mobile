import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

import 'test_helpers.dart';

Widget _listScreen([MockClientHandler handler = fakeBackend]) {
  final api = fakeApiClient(handler);
  return MultiProvider(
    providers: [
      Provider.value(value: api),
      ChangeNotifierProvider(create: (_) => AuthState(api)),
    ],
    child: const MaterialApp(home: EducationListScreen()),
  );
}

void main() {
  testWidgets('shows a spinner, then the entries, and opens the detail', (
    tester,
  ) async {
    await tester.pumpWidget(_listScreen());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('AUG 2025 – PRESENT'), findsOneWidget);
    expect(find.text('Bachelor · Computer Science'), findsOneWidget);

    await tester.tap(find.text('Universitas Indonesia'));
    await tester.pumpAndSettle();

    expect(find.byType(EducationDetailScreen), findsOneWidget);
    for (final text in [
      'DEGREE',
      'Bachelor',
      '18 Aug 2025',
      'Present',
      'Fasilkom UI.',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('shows the empty state with pull-to-refresh', (tester) async {
    await tester.pumpWidget(_listScreen((_) async => http.Response('[]', 200)));
    await tester.pumpAndSettle();

    expect(find.text('No education found.'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets('shows the error state and Retry reloads', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _listScreen((_) async {
        calls++;
        return calls == 1
            ? http.Response('Internal Server Error', 500)
            : http.Response(jsonEncode([sampleEducationJson]), 200);
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('Failed to load education'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('a very long server error stays on screen with Retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final html = '<html>${'<div>traceback line</div>' * 300}</html>';
    await tester.pumpWidget(_listScreen((_) async => http.Response(html, 500)));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Retry').hitTestable(), findsOneWidget);
  });

  testWidgets('home card and drawer both open the list', (tester) async {
    await tester.pumpWidget(testApp());

    await tester.tap(find.text('View Education'));
    await tester.pumpAndSettle();
    expect(find.byType(EducationListScreen), findsOneWidget);
    expect(find.text('Universitas Indonesia'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    final tile = tester.widget<ListTile>(
      find.ancestor(
        of: find.descendant(
          of: find.byType(Drawer),
          matching: find.text('View Education'),
        ),
        matching: find.byType(ListTile),
      ),
    );
    expect(tile.selected, isTrue);
  });
}
