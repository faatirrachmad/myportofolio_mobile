import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Host page with a button that opens the form like the real app does.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  String _result = 'none';

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Text('result: $_result'),
        ElevatedButton(
          onPressed: () async {
            final created = await openExperienceForm(context);
            setState(() => _result = '$created');
          },
          child: const Text('open'),
        ),
      ],
    ),
  );
}

Future<AuthState> _pumpHost(
  WidgetTester tester,
  MockClientHandler handler, {
  String? token,
}) async {
  final api = ApiClient(
    baseUrl: 'http://localhost:8000',
    client: MockClient(handler),
  );
  final auth = AuthState(api, initialToken: token);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider.value(value: auth),
      ],
      child: const MaterialApp(home: _Host()),
    ),
  );
  return auth;
}

Future<void> _fillRequiredFields(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Judul pengalaman'),
    'Asisten Dosen',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Deskripsi'),
    'Membantu tutorial.',
  );
}

void main() {
  testWidgets('opening the form requires login first', (tester) async {
    await _pumpHost(tester, (_) async => http.Response('{}', 200));

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
    expect(find.text('Tambah Pengalaman'), findsNothing);
  });

  testWidgets('invalid input is rejected before any request', (tester) async {
    var requests = 0;
    await _pumpHost(tester, (_) async {
      requests++;
      return http.Response('{}', 201);
    }, token: 'valid');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Thumbnail URL (opsional)'),
      'bukan-url',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Judul pengalaman tidak boleh kosong.'), findsOneWidget);
    expect(find.text('Masukkan URL HTTP/HTTPS yang valid.'), findsOneWidget);
    expect(requests, 0);
  });

  testWidgets('valid input is POSTed with the token and closes the form', (
    tester,
  ) async {
    late http.Request captured;
    await _pumpHost(tester, (request) async {
      captured = request;
      return http.Response(
        jsonEncode({
          'id': 'new',
          ...jsonDecode(request.body) as Map<String, dynamic>,
        }),
        201,
      );
    }, token: 'valid');

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _fillRequiredFields(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(captured.headers['Authorization'], 'Token valid');
    expect(jsonDecode(captured.body)['title'], 'Asisten Dosen');
    expect(find.text('result: true'), findsOneWidget);
    expect(find.textContaining('berhasil disimpan'), findsOneWidget);
  });

  testWidgets('a 401 clears the token and asks to log in again', (
    tester,
  ) async {
    final auth = await _pumpHost(
      tester,
      (_) async => http.Response(jsonEncode({'detail': 'Invalid token.'}), 401),
      token: 'expired',
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await _fillRequiredFields(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(auth.isLoggedIn, isFalse);
    expect(find.text('Sesi berakhir. Silakan login kembali.'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Login'), findsOneWidget);
  });
}
