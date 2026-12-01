import 'package:core_package/core_package.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _badResponse(int status, {dynamic data, String? statusMessage}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      statusMessage: statusMessage,
      data: data,
    ),
  );
}

void main() {
  group('server error messages', () {
    test('401 uses the message from the response body', () {
      final failure = ExceptionMapper.toFailure(
        _badResponse(401, data: {'message': 'Invalid email or password.'}),
      );

      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.message, 'Invalid email or password.');
    });

    test('other statuses use the message from the response body', () {
      final failure = ExceptionMapper.toFailure(
        _badResponse(409, data: {'message': 'Email already registered.'}),
      );

      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'Email already registered.');
    });

    test('understands error, detail and nested error.message bodies', () {
      expect(
        ExceptionMapper.toFailure(_badResponse(400, data: {'error': 'Bad'}))
            .message,
        'Bad',
      );
      expect(
        ExceptionMapper.toFailure(_badResponse(400, data: {'detail': 'Nope'}))
            .message,
        'Nope',
      );
      expect(
        ExceptionMapper.toFailure(
          _badResponse(422, data: {
            'error': {'message': 'Nested'},
          }),
        ).message,
        'Nested',
      );
    });

    test('keeps the previous behavior when the body has no message', () {
      expect(
        ExceptionMapper.toFailure(_badResponse(401)),
        const UnauthorizedFailure(),
      );
      expect(
        ExceptionMapper.toFailure(_badResponse(500, statusMessage: 'Oops'))
            .message,
        'Oops',
      );
      expect(
        ExceptionMapper.toFailure(_badResponse(503)).message,
        'Server error (503).',
      );
    });

    test('ignores blank and non-text messages', () {
      expect(
        ExceptionMapper.toFailure(_badResponse(500, data: {'message': '  '}))
            .message,
        'Server error (500).',
      );
      expect(
        ExceptionMapper.toFailure(_badResponse(500, data: 'plain text'))
            .message,
        'Server error (500).',
      );
    });
  });

  test('transform timeouts map to a timeout failure instead of throwing', () {
    final failure = ExceptionMapper.toFailure(
      DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.transformTimeout,
      ),
    );

    expect(failure, isA<TimeoutFailure>());
  });
}
