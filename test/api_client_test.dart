import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const baseUrl = 'http://localhost:8000';

  group('Experience JSON', () {
    test('fromJson reads snake_case fields from DRF', () {
      final experience = Experience.fromJson({
        'id': '2b7c9a3e-0000-4000-8000-000000000001',
        'title': 'Asisten Dosen PBP',
        'description': 'Membantu tutorial Flutter.',
        'category': 'part-time',
        'thumbnail': null,
        'started_at': '2026-08-01T00:00:00Z',
        'ended_at': null,
      });

      expect(experience.id, '2b7c9a3e-0000-4000-8000-000000000001');
      expect(experience.categoryLabel, 'Part-Time');
      expect(experience.startedAt, DateTime.utc(2026, 8));
      expect(experience.isOngoing, isTrue);
    });

    test('fromJson falls back to the default category', () {
      final experience = Experience.fromJson({
        'title': 'Tanpa kategori',
        'description': '-',
      });

      expect(experience.category, Experience.defaultCategory);
    });

    test('toJson never sends server-managed fields', () {
      final json = Experience(
        id: 'should-not-be-sent',
        title: 'Freelance Developer',
        description: 'Membuat aplikasi mobile.',
        category: 'freelance',
        startedAt: DateTime.utc(2026),
        endedAt: DateTime.utc(2026, 6, 30),
      ).toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('started_at'), isFalse);
      expect(json['ended_at'], '2026-06-30T00:00:00.000Z');
      expect(json['category'], 'freelance');
    });
  });

  group('ApiClient experiences', () {
    test('getExperiences calls the public endpoint without a token', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: '$baseUrl/',
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode([
              {
                'id': '1',
                'title': 'Volunteer',
                'description': 'Panitia acara.',
                'category': 'volunteer',
              },
            ]),
            200,
          );
        }),
      );

      final experiences = await client.getExperiences();

      expect(captured.method, 'GET');
      expect(captured.url.toString(), '$baseUrl/api/v1/experiences/');
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(experiences.single.title, 'Volunteer');
    });

    test('createExperience sends the token and JSON body', () async {
      late http.Request captured;
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'id': 'new-id',
              ...jsonDecode(request.body) as Map<String, dynamic>,
            }),
            201,
          );
        }),
      );

      final created = await client.createExperience(
        experience: const Experience(
          title: 'Research Assistant',
          description: 'Riset HCI.',
          category: 'research',
        ),
        token: 'abc123',
      );

      expect(captured.method, 'POST');
      expect(captured.url.path, '/api/v1/experiences/');
      expect(captured.headers['Authorization'], 'Token abc123');
      expect(jsonDecode(captured.body), {
        'title': 'Research Assistant',
        'description': 'Riset HCI.',
        'category': 'research',
        'thumbnail': null,
        'ended_at': null,
      });
      expect(created.id, 'new-id');
    });

    test('non-2xx responses throw ApiException with the DRF detail', () {
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient(
          (_) async =>
              http.Response(jsonEncode({'detail': 'Invalid token.'}), 401),
        ),
      );

      expect(
        client.createExperience(
          experience: const Experience(title: 'x', description: 'y'),
          token: 'expired',
        ),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Invalid token.'),
        ),
      );
    });

    test('field validation errors are joined into one message', () {
      final client = ApiClient(
        baseUrl: baseUrl,
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'title': ['This field may not be blank.'],
            }),
            400,
          ),
        ),
      );

      expect(
        client.getExperiences(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('title'),
          ),
        ),
      );
    });
  });
}
