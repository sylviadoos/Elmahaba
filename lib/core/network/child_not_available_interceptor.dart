import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/error/dio_exception_handler.dart';
import 'package:al_mahhaba_school/core/network/child_not_available_notifier.dart';

/// Tells [ChildNotAvailableNotifier] when the school refuses a request
/// because its child was withdrawn (`child_not_available`), with the
/// child: `v1/parent/children/146/…`, or `?student_id=146` (the chat's).
@singleton
class ChildNotAvailableInterceptor extends Interceptor {
  ChildNotAvailableInterceptor(this._notifier);

  final ChildNotAvailableNotifier _notifier;

  static final _childInPath = RegExp(r'/children/(\d+)(/|$)');

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (DioExceptionHandler.handle(err) case final ServerException exception
        when exception.isChildNotAvailable) {
      _notifier.report(
        ChildNotAvailable(
          studentId: studentIdOf(err.requestOptions),
          exception: exception,
        ),
      );
    }
    handler.next(err);
  }

  /// The child [request] is about; null when it names none.
  static int? studentIdOf(RequestOptions request) {
    final inPath = _childInPath.firstMatch(request.uri.path)?.group(1);
    final asked =
        inPath ??
        request.queryParameters['student_id']?.toString() ??
        switch (request.data) {
          final Map<dynamic, dynamic> body => body['student_id']?.toString(),
          _ => null,
        };
    return int.tryParse(asked ?? '');
  }
}
