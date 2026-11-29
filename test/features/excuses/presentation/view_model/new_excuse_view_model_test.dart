import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_details_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_type_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/new_excuse_entity.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/new_excuse_event.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/new_excuse_state.dart';
import 'package:al_mahhaba_school/features/excuses/presentation/view_model/new_excuse_view_model.dart';

import '../../../../helpers/result_dummy.dart';
import '../../excuses_fixtures.dart';
import '../../excuses_mocks.mocks.dart';

void main() {
  late MockGetExcuseTypesUseCase getTypes;
  late MockSubmitExcuseUseCase submitExcuse;

  setUpAll(() {
    provideResultDummy<List<ExcuseTypeEntity>>();
    provideResultDummy<ExcuseDetailsEntity>();
  });

  setUp(() {
    getTypes = MockGetExcuseTypesUseCase();
    submitExcuse = MockSubmitExcuseUseCase();
  });

  NewExcuseViewModel build() => NewExcuseViewModel(getTypes, submitExcuse);

  const types = [illness, medicalAppointment];

  const excuse = NewExcuseEntity(
    attendanceId: 5521,
    excuseTypeId: 2,
    note: 'Doctor visit — fever',
    documents: ['/tmp/report.pdf'],
  );

  group('the types', () {
    blocTest<NewExcuseViewModel, NewExcuseState>(
      'loading, then the school\'s types',
      setUp: () => when(
        getTypes(),
      ).thenAnswer((_) async => const Success(data: types)),
      build: build,
      act: (model) => model.doAction(const LoadExcuseTypesEvent()),
      expect: () => const [
        NewExcuseState(types: BaseState.loading()),
        NewExcuseState(types: BaseState.success(types)),
      ],
    );

    blocTest<NewExcuseViewModel, NewExcuseState>(
      'didn\'t come: the error, to try again',
      setUp: () => when(
        getTypes(),
      ).thenAnswer((_) async => const Failure(exception: NetworkException())),
      build: build,
      act: (model) => model.doAction(const LoadExcuseTypesEvent()),
      expect: () => const [
        NewExcuseState(types: BaseState.loading()),
        NewExcuseState(types: BaseState.error(NetworkException())),
      ],
    );

    blocTest<NewExcuseViewModel, NewExcuseState>(
      'asked twice while loading: asked once',
      setUp: () => when(
        getTypes(),
      ).thenAnswer((_) async => const Success(data: types)),
      build: build,
      act: (model) => Future.wait([
        model.doAction(const LoadExcuseTypesEvent()),
        model.doAction(const LoadExcuseTypesEvent()),
      ]),
      verify: (_) => verify(getTypes()).called(1),
    );
  });

  group('sending', () {
    blocTest<NewExcuseViewModel, NewExcuseState>(
      'the excuse with its type; the types stay on screen',
      setUp: () => when(
        submitExcuse(7, excuse),
      ).thenAnswer((_) async => const Failure(exception: NetworkException())),
      build: build,
      seed: () => const NewExcuseState(types: BaseState.success(types)),
      act: (model) =>
          model.doAction(const SubmitExcuseEvent(childId: 7, excuse: excuse)),
      expect: () => const [
        NewExcuseState(
          types: BaseState.success(types),
          sending: BaseState.loading(),
        ),
        NewExcuseState(
          types: BaseState.success(types),
          sending: BaseState.error(NetworkException()),
        ),
      ],
      verify: (_) => verify(submitExcuse(7, excuse)).called(1),
    );

    blocTest<NewExcuseViewModel, NewExcuseState>(
      'tapped again while sending: sent once',
      setUp: () => when(
        submitExcuse(7, excuse),
      ).thenAnswer((_) async => const Failure(exception: NetworkException())),
      build: build,
      act: (model) => Future.wait([
        model.doAction(const SubmitExcuseEvent(childId: 7, excuse: excuse)),
        model.doAction(const SubmitExcuseEvent(childId: 7, excuse: excuse)),
      ]),
      verify: (_) => verify(submitExcuse(7, excuse)).called(1),
    );
  });
}
