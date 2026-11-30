import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Widget _wrap(ApiClient apiClient, Widget child) => MultiProvider(
  providers: [
    Provider<ApiClient>.value(value: apiClient),
    ChangeNotifierProvider(create: (_) => AuthState(apiClient)),
  ],
  child: MaterialApp(home: child),
);

ApiClient _clientReturning(List<http.Response> responses) {
  var call = 0;
  return ApiClient(
    baseUrl: 'http://localhost:8000',
    client: MockClient((_) async => responses[call++]),
  );
}

void main() {
  testWidgets('shows experiences and opens the detail screen', (tester) async {
    final client = _clientReturning([
      http.Response(
        jsonEncode([
          {
            'id': '1',
            'title': 'Asisten Dosen PBP',
            'description': 'Membantu tutorial Flutter.',
            'category': 'part-time',
            'thumbnail': null,
            'started_at': '2026-08-01T00:00:00Z',
            'ended_at': null,
          },
        ]),
        200,
      ),
    ]);

    await tester.pumpWidget(_wrap(client, const ExperienceListScreen()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Asisten Dosen PBP'), findsOneWidget);

    await tester.tap(find.text('Asisten Dosen PBP'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Pengalaman'), findsOneWidget);
    expect(find.text('Membantu tutorial Flutter.'), findsOneWidget);
    expect(find.text('Masih berjalan'), findsOneWidget);
  });

  testWidgets('shows an empty state', (tester) async {
    final client = _clientReturning([http.Response('[]', 200)]);

    await tester.pumpWidget(_wrap(client, const ExperienceListScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada pengalaman.'), findsOneWidget);
  });

  testWidgets('shows an error with a working Retry button', (tester) async {
    final client = _clientReturning([
      http.Response('Server error', 500),
      http.Response('[]', 200),
    ]);

    await tester.pumpWidget(_wrap(client, const ExperienceListScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal memuat pengalaman'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada pengalaman.'), findsOneWidget);
  });
}
