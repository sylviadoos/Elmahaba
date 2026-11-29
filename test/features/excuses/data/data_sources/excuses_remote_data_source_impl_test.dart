import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/core/network/api_endpoints.dart';
import 'package:al_mahhaba_school/core/network/api_service.dart';
import 'package:al_mahhaba_school/features/excuses/data/data_sources/excuses_remote_data_source_impl.dart';
import 'package:al_mahhaba_school/features/excuses/data/models/new_excuse_model.dart';

import 'excuses_remote_data_source_impl_test.mocks.dart';

@GenerateNiceMocks([MockSpec<ApiService>()])
void main() {
  late MockApiService api;
  late ExcusesRemoteDataSourceImpl dataSource;

  setUp(() {
    api = MockApiService();
    dataSource = ExcusesRemoteDataSourceImpl(api, MockApiService());
  });

  group('excuse types', () {
    test('the school\'s list, both names of each', () async {
      when(api.get(ApiEndpoints.excuseTypes)).thenAnswer(
        (_) async => {
          'status': 'success',
          'data': {
            'excuse_types': [
              {
                'id': 1,
                'name': 'مرض',
                'name_en': 'Illness',
                'name_ar': 'مرض',
              },
              {
                'id': 4,
                'name': 'أخرى',
                'name_en': 'Other',
                'name_ar': 'أخرى',
              },
            ],
          },
        },
      );

      final types = await dataSource.getExcuseTypes();

      expect(
        [for (final type in types) (type.id, type.nameEn, type.nameAr)],
        [(1, 'Illness', 'مرض'), (4, 'Other', 'أخرى')],
      );
    });

    test('none: an empty list, not an error', () async {
      when(api.get(ApiEndpoints.excuseTypes)).thenAnswer(
        (_) async => {
          'status': 'success',
          'data': {'excuse_types': null},
        },
      );

      expect(await dataSource.getExcuseTypes(), isEmpty);
    });
  });

  group('sending an excuse', () {
    test('the absence, the type and the note go with it', () async {
      when(
        api.upload(
          ApiEndpoints.childExcuses(7),
          formData: anyNamed('formData'),
        ),
      ).thenAnswer((_) async => {'data': <String, dynamic>{'id': 9}});

      await dataSource.submitExcuse(
        7,
        const NewExcuseModel(
          attendanceId: 5521,
          excuseTypeId: 2,
          note: 'Doctor visit — fever',
          documents: [],
        ),
      );

      final sent =
          verify(
                api.upload(
                  ApiEndpoints.childExcuses(7),
                  formData: captureAnyNamed('formData'),
                ),
              ).captured.single
              as FormData;
      expect(
        {for (final field in sent.fields) field.key: field.value},
        {
          'attendance_id': '5521',
          'excuse_type_id': '2',
          'note': 'Doctor visit — fever',
        },
      );
    });

    test('no note: left out, the type still goes', () {
      const excuse = NewExcuseModel(
        attendanceId: 5521,
        excuseTypeId: 4,
        documents: [],
      );

      expect({for (final field in excuse.fields) field.key: field.value}, {
        'attendance_id': '5521',
        'excuse_type_id': '4',
      });
    });
  });
}
