import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/error/dio_exception_handler.dart';
import 'package:al_mahhaba_school/core/network/api_keys.dart';
import 'package:al_mahhaba_school/core/network/session_ended_notifier.dart';
import 'package:al_mahhaba_school/core/network/status_code.dart';

/// Tells [SessionEndedNotifier] when the server refuses the parent's token
/// on any request: a 401 whatever the API calls it (`unauthenticated`,
/// `session_replaced`, its own words), or `account_withdrawn`. Only for a
/// request that sent a token, so a wrong password on Log in isn't one.
@singleton
class SessionEndedInterceptor extends Interceptor {
  SessionEndedInterceptor(this._sessionEnded);

  final SessionEndedNotifier _sessionEnded;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.requestOptions.headers.containsKey(ApiKeys.authorization)) {
      final exception = DioExceptionHandler.handle(err);
      if (exception is UnauthorizedException ||
          exception.statusCode == StatusCode.expiredToken) {
        _sessionEnded.report(exception);
      }
    }
    handler.next(err);
  }
}
