import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:al_mahhaba_school/core/network/child_not_available_interceptor.dart';
import 'package:al_mahhaba_school/core/network/child_not_available_notifier.dart';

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

/// As the API sends it, for any request about a withdrawn child.
const _withdrawn = <String, dynamic>{
  'code': 'child_not_available',
  'reason': 'withdrawn',
  'message':
      'تم سحب هذا الطالب من المدرسة، ولا يمكن عرض بياناته. للاستفسار يرجى '
      'التواصل مع المدرسة.',
  'message_en':
      'This student has been withdrawn from the school, so their '
      'information cannot be shown. Please contact the school for any '
      'questions.',
};

void main() {
  late ChildNotAvailableNotifier notifier;
  late List<ChildNotAvailable> reports;

  setUp(() {
    notifier = ChildNotAvailableNotifier();
    reports = [];
    notifier.reports.listen(reports.add);
  });

  tearDown(() => notifier.dispose());

  /// [path] (with [query]) answered with [status] and [body].
  Future<void> request(
    String path,
    int status,
    Map<String, dynamic> body, {
    Map<String, dynamic>? query,
  }) async {
    final dio = Dio(BaseOptions(baseUrl: 'https://school.test/api/'))
      ..httpClientAdapter = _Answer(status, body)
      ..interceptors.add(ChildNotAvailableInterceptor(notifier));
    try {
      await dio.get<dynamic>(path, queryParameters: query);
    } on DioException {
      // The page's own request fails as before.
    }
    await Future<void>.delayed(Duration.zero);
  }

  test(
    'a withdrawn child\'s results: that child, with the school\'s words',
    () async {
      await request('v1/parent/children/710/results-v2', 404, _withdrawn);

      expect(reports, hasLength(1));
      expect(reports.single.studentId, 710);
      expect(reports.single.exception.isChildNotAvailable, isTrue);
      expect(reports.single.exception.message, _withdrawn['message']);
      expect(
        reports.single.exception.body['message_en'],
        _withdrawn['message_en'],
      );
    },
  );

  test('the child named in the query, as the chat names it', () async {
    await request(
      'v1/parent/chat',
      404,
      _withdrawn,
      query: {'student_id': 710},
    );

    expect(reports.single.studentId, 710);
  });

  test('naming no child: reported all the same', () async {
    await request('v1/parent/dashboard', 404, _withdrawn);

    expect(reports.single.studentId, isNull);
  });

  test('any other error, a 404 too: nothing', () async {
    await request('v1/parent/children/710/fees', 404, const {
      'code': 'not_found',
      'message': 'Not found.',
    });
    await request('v1/parent/children/710/fees', 500, const {});

    expect(reports, isEmpty);
  });
}
