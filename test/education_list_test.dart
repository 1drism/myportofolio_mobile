import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:provider/provider.dart';

import 'test_helpers.dart';

Widget _listScreen([MockClientHandler handler = fakeBackend]) =>
    Provider<ApiClient>.value(
      value: fakeApiClient(handler),
      child: const MaterialApp(home: EducationListScreen()),
    );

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
}
