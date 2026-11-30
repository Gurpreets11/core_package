import 'dart:typed_data';

import 'package:core_package/core_package.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [handler]'s response, without any network.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status) => ResponseBody.fromString(
      '{"status": $status}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late int refreshCalls;
  late int expiredCalls;

  setUp(() {
    refreshCalls = 0;
    expiredCalls = 0;
  });

  /// A Dio whose server accepts only `Bearer new` and answers 401 otherwise.
  ({Dio dio, _FakeAdapter adapter}) buildDio({
    Future<String?> Function()? refresh,
    List<String> skipPaths = const [],
    bool acceptAnyToken = false,
  }) {
    final adapter = _FakeAdapter((options) {
      final authorized =
          acceptAnyToken || options.headers['Authorization'] == 'Bearer new';
      return _json(authorized ? 200 : 401);
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshToken: refresh ??
            () async {
              refreshCalls++;
              return 'new';
            },
        onSessionExpired: () async => expiredCalls++,
        skipPaths: skipPaths,
      ),
    );
    return (dio: dio, adapter: adapter);
  }

  Options oldToken() => Options(headers: {'Authorization': 'Bearer old'});

  test('refreshes the token and retries the request once', () async {
    final (:dio, :adapter) = buildDio();

    final response = await dio.get<dynamic>('/data', options: oldToken());

    expect(response.statusCode, 200);
    expect(refreshCalls, 1);
    expect(expiredCalls, 0);
    expect(adapter.requests, hasLength(2));
    expect(adapter.requests.last.headers['Authorization'], 'Bearer new');
  });

  test('concurrent failures share a single refresh', () async {
    final (:dio, adapter: _) = buildDio(
      refresh: () async {
        refreshCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return 'new';
      },
    );

    final responses = await Future.wait([
      dio.get<dynamic>('/a', options: oldToken()),
      dio.get<dynamic>('/b', options: oldToken()),
      dio.get<dynamic>('/c', options: oldToken()),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(refreshCalls, 1);
    expect(expiredCalls, 0);
  });

  test('ends the session when refreshing returns no token', () async {
    final (:dio, :adapter) = buildDio(
      refresh: () async {
        refreshCalls++;
        return null;
      },
    );

    await expectLater(
      dio.get<dynamic>('/data', options: oldToken()),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );

    expect(refreshCalls, 1);
    expect(expiredCalls, 1);
    expect(adapter.requests, hasLength(1));
  });

  test('ends the session when refreshing throws', () async {
    final (:dio, adapter: _) = buildDio(
      refresh: () async {
        refreshCalls++;
        throw StateError('refresh endpoint down');
      },
    );

    await expectLater(
      dio.get<dynamic>('/data', options: oldToken()),
      throwsA(isA<DioException>()),
    );

    expect(expiredCalls, 1);
  });

  test('does not loop when the retried request is still unauthorized',
      () async {
    final (:dio, :adapter) = buildDio(
      refresh: () async {
        refreshCalls++;
        return 'still-bad';
      },
    );

    await expectLater(
      dio.get<dynamic>('/data', options: oldToken()),
      throwsA(isA<DioException>()),
    );

    expect(refreshCalls, 1);
    expect(adapter.requests, hasLength(2));
  });

  test('skipPaths never trigger a refresh', () async {
    final (:dio, :adapter) = buildDio(skipPaths: ['/auth/login']);

    await expectLater(
      dio.post<dynamic>('/auth/login', options: oldToken()),
      throwsA(isA<DioException>()),
    );

    expect(refreshCalls, 0);
    expect(expiredCalls, 0);
    expect(adapter.requests, hasLength(1));
  });

  test('leaves non-401 errors alone', () async {
    final adapter = _FakeAdapter((_) => _json(500));
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(
      TokenRefreshInterceptor(
        dio: dio,
        refreshToken: () async {
          refreshCalls++;
          return 'new';
        },
        onSessionExpired: () async => expiredCalls++,
      ),
    );

    await expectLater(dio.get<dynamic>('/data'), throwsA(isA<DioException>()));

    expect(refreshCalls, 0);
    expect(expiredCalls, 0);
  });

  test('successful requests pass straight through', () async {
    final (:dio, :adapter) = buildDio(acceptAnyToken: true);

    final response = await dio.get<dynamic>('/data', options: oldToken());

    expect(response.statusCode, 200);
    expect(refreshCalls, 0);
    expect(adapter.requests, hasLength(1));
  });
}
