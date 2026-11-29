import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/network/session_ended_interceptor.dart';
import 'package:al_mahhaba_school/core/network/session_ended_notifier.dart';

/// Answers every request with [status] and [body].
class _Answer implements HttpClientAdapter {
  _Answer(this.status, this.body);

  final int status;
  final Map<String, dynamic> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late SessionEndedNotifier sessionEnded;

  setUp(() => sessionEnded = SessionEndedNotifier());

  /// A request answered with [status] and [body]; with the parent's token
  /// unless [signedIn] is false.
  Future<void> request(
    int status,
    Map<String, dynamic> body, {
    bool signedIn = true,
  }) async {
    final dio = Dio(BaseOptions(baseUrl: 'https://school.test/'))
      ..httpClientAdapter = _Answer(status, body)
      ..interceptors.add(SessionEndedInterceptor(sessionEnded));
    try {
      await dio.get<dynamic>(
        'v1/parent/children/9/results-v2',
        options: Options(
          headers: {if (signedIn) 'Authorization': 'Bearer token'},
        ),
      );
    } on DioException {
      // The page's own request fails as before.
    }
  }

  test('logged in on another phone: said, for every page', () async {
    await request(401, {
      'code': 'session_replaced',
      'message': 'Your account was logged in on another device.',
    });

    expect(
      sessionEnded.value,
      isA<UnauthorizedException>().having(
        (e) => e.isSessionReplaced,
        'isSessionReplaced',
        isTrue,
      ),
    );
  });

  test('a 401 in the school\'s own words counts too', () async {
    await request(401, {'code': 'token_revoked', 'message': 'يرجى الدخول'});

    expect(sessionEnded.value?.statusCode, 401);
  });

  test('the account closed: said, whatever the status', () async {
    await request(403, {'code': 'account_withdrawn', 'message': '…'});

    expect(
      sessionEnded.value,
      isA<UnauthorizedException>().having(
        (e) => e.isAccountWithdrawn,
        'isAccountWithdrawn',
        isTrue,
      ),
    );
  });

  test('the first reason is kept', () async {
    await request(401, {'code': 'session_replaced'});
    await request(401, {'code': 'unauthenticated'});

    expect(
      (sessionEnded.value! as UnauthorizedException).isSessionReplaced,
      isTrue,
    );
  });

  test('any other error: nothing', () async {
    await request(422, {'code': 'validation_failed', 'message': '…'});
    await request(500, {'message': 'Server error'});

    expect(sessionEnded.value, isNull);
  });

  test('no token sent (a wrong password on Log in): nothing', () async {
    await request(401, {
      'code': 'invalid_credentials',
      'message': 'Wrong mobile or password.',
    }, signedIn: false);

    expect(sessionEnded.value, isNull);
  });
}
