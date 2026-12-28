import 'package:flutter_env_flavor/core/error/app_exception.dart';
import 'package:flutter_env_flavor/core/network/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  ApiClient createClient(
    MockClientHandler handler, {
    String baseUrl = 'https://example.com',
    Duration timeout = const Duration(seconds: 1),
  }) => ApiClient(
    baseUrl: baseUrl,
    httpClient: MockClient(handler),
    timeout: timeout,
  );

  for (final baseUrl in [
    'https://staging.example.com/api',
    'https://staging.example.com/api/',
  ]) {
    test('keeps the path of the base URL $baseUrl', () async {
      late Uri requested;
      final client = createClient(baseUrl: baseUrl, (request) async {
        requested = request.url;
        return http.Response('[]', 200);
      });

      await client.get('posts');

      expect(requested, Uri.parse('https://staging.example.com/api/posts'));
    });
  }

  test('returns the decoded body for any 2xx status', () async {
    final client = createClient((_) async => http.Response('{"id": 101}', 201));

    expect(await client.get('posts/101'), {'id': 101});
  });

  test('throws ServerException for other statuses', () {
    final client = createClient((_) async => http.Response('', 503));

    expect(
      client.get('posts'),
      throwsA(
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 503),
      ),
    );
  });

  test('throws NetworkException when the connection fails', () {
    final client = createClient((_) => throw http.ClientException('offline'));

    expect(client.get('posts'), throwsA(isA<NetworkException>()));
  });

  test('throws NetworkException when the server is too slow', () {
    final client = createClient(
      timeout: const Duration(milliseconds: 10),
      (_) => Future.delayed(
        const Duration(milliseconds: 100),
        () => http.Response('[]', 200),
      ),
    );

    expect(client.get('posts'), throwsA(isA<NetworkException>()));
  });

  test('throws InvalidResponseException when the body is not JSON', () {
    final client = createClient((_) async => http.Response('<html>', 200));

    expect(client.get('posts'), throwsA(isA<InvalidResponseException>()));
  });
}
