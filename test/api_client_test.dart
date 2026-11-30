import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

const _baseUrl = 'http://test.local';

const _projectJson = {
  'id': '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
  'title': 'Portfolio',
  'description': 'My site',
  'tech_stack': 'Django, Flutter',
  'project_url': 'https://example.com',
  'project_image_url': '',
};

void main() {
  test('getProjects parses the project list', () async {
    final client = ApiClient(
      baseUrl: _baseUrl,
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.toString(), '$_baseUrl/api/v1/projects/');
        return http.Response(jsonEncode([_projectJson]), 200);
      }),
    );

    final projects = await client.getProjects();

    expect(projects, hasLength(1));
    expect(projects.first.title, 'Portfolio');
  });

  test('non-2xx response throws ApiException with the status code', () async {
    final client = ApiClient(
      baseUrl: _baseUrl,
      client: MockClient((_) async => http.Response('Server error', 500)),
    );

    expect(
      client.getProjects(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 500)),
    );
  });

  test('createProject sends the token header and JSON body', () async {
    late http.Request sent;
    final client = ApiClient(
      baseUrl: _baseUrl,
      client: MockClient((request) async {
        sent = request;
        return http.Response(jsonEncode(_projectJson), 201);
      }),
    );

    final created = await client.createProject(
      const Project(
        title: 'Portfolio',
        description: 'My site',
        techStack: 'Django, Flutter',
        projectUrl: 'https://example.com',
      ),
      token: 'abc123',
    );

    expect(sent.method, 'POST');
    expect(sent.headers['Authorization'], 'Token abc123');
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['tech_stack'], 'Django, Flutter');
    expect(body.containsKey('id'), isFalse);
    expect(created.id, _projectJson['id']);
  });

  test('obtainToken returns the token and logout sends it', () async {
    final client = ApiClient(
      baseUrl: _baseUrl,
      client: MockClient((request) async {
        if (request.url.path == '/api/v1/auth/token/') {
          return http.Response(jsonEncode({'token': 'abc123'}), 200);
        }
        expect(request.url.path, '/api/v1/auth/logout/');
        expect(request.headers['Authorization'], 'Token abc123');
        return http.Response('', 204);
      }),
    );

    final token = await client.obtainToken('user', 'pass');
    expect(token, 'abc123');
    await client.logout(token: token);
  });

  group('education', () {
    const educationJson = {
      'id': 'edu-1',
      'institution': 'Universitas Indonesia',
      'faculty_or_major': 'Computer Science',
      'degree': 'Bachelor',
      'started_at': '2025-08-18',
      'ended_at': null,
      'description': '',
      'is_ongoing': true,
      'star_count': 0,
      'is_starred': false,
      'starred_by_names': '',
    };

    test('getEducation parses the public list', () async {
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.toString(), '$_baseUrl/api/v1/education/');
          expect(request.headers.containsKey('Authorization'), isFalse);
          return http.Response(jsonEncode([educationJson]), 200);
        }),
      );

      final entries = await client.getEducation();

      expect(entries.single.institution, 'Universitas Indonesia');
      expect(entries.single.isOngoing, isTrue);
    });

    test('getEducation throws ApiException on non-2xx', () {
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient((_) async => http.Response('Not Found', 404)),
      );

      expect(
        client.getEducation(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
      );
    });

    test('createEducation sends token, no id, and date-only strings', () async {
      late http.Request sent;
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient((request) async {
          sent = request;
          return http.Response(jsonEncode(educationJson), 201);
        }),
      );

      final created = await client.createEducation(
        Education(
          institution: 'Universitas Indonesia',
          facultyOrMajor: 'Computer Science',
          degree: 'Bachelor',
          startedAt: DateTime(2025, 8, 18),
          endedAt: DateTime(2029, 7, 1),
        ),
        token: 'abc123',
      );

      expect(sent.method, 'POST');
      expect(sent.url.path, '/api/v1/education/');
      expect(sent.headers['Authorization'], 'Token abc123');
      final body = jsonDecode(sent.body) as Map<String, dynamic>;
      expect(body.containsKey('id'), isFalse);
      expect(body['started_at'], '2025-08-18');
      expect(body['ended_at'], '2029-07-01');
      expect(created.id, 'edu-1');
    });

    test('createEducation throws ApiException on 401', () {
      final client = ApiClient(
        baseUrl: _baseUrl,
        client: MockClient((_) async => http.Response('Invalid token.', 401)),
      );

      expect(
        client.createEducation(
          Education(
            institution: 'UI',
            facultyOrMajor: 'CS',
            degree: 'Bachelor',
            startedAt: DateTime(2025, 8, 18),
          ),
          token: 'stale',
        ),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );
    });
  });
}
