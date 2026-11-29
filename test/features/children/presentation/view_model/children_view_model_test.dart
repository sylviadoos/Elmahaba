import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/features/children/data/models/child_model.dart';
import 'package:al_mahhaba_school/features/children/domain/entities/child_entity.dart';
import 'package:al_mahhaba_school/features/children/domain/entities/link_child_request_entity.dart';
import 'package:al_mahhaba_school/features/children/domain/entities/link_child_result_entity.dart';
import 'package:al_mahhaba_school/features/children/presentation/view_model/children_event.dart';
import 'package:al_mahhaba_school/features/children/presentation/view_model/children_state.dart';
import 'package:al_mahhaba_school/features/children/presentation/view_model/children_view_model.dart';

import '../../../../helpers/result_dummy.dart';
import '../../children_fixtures.dart';
import '../../children_mocks.mocks.dart';

void main() {
  late MockGetSavedChildrenUseCase getSaved;
  late MockGetChildrenUseCase getChildren;
  late MockLinkChildUseCase linkChild;
  late MockGetSelectedChildUseCase getSelected;
  late MockSaveSelectedChildUseCase saveSelected;
  late MockMarkChildWithdrawnUseCase markWithdrawn;
  late ChildrenViewModel viewModel;

  setUpAll(() {
    provideResultDummy<List<ChildEntity>>();
    provideResultDummy<LinkChildResultEntity>();
  });

  setUp(() {
    getSaved = MockGetSavedChildrenUseCase();
    getChildren = MockGetChildrenUseCase();
    linkChild = MockLinkChildUseCase();
    getSelected = MockGetSelectedChildUseCase();
    saveSelected = MockSaveSelectedChildUseCase();
    markWithdrawn = MockMarkChildWithdrawnUseCase();
    viewModel = ChildrenViewModel(
      getSaved,
      getChildren,
      linkChild,
      getSelected,
      saveSelected,
      markWithdrawn,
    );
  });

  tearDown(() => viewModel.close());

  test(
    'a code texted to the child\'s phone: the check, nothing linked yet',
    () async {
      when(
        linkChild(any),
      ).thenAnswer((_) async => Success(data: ChildLinkCodeSent(verification)));

      await viewModel.doAction(
        const LinkChildEvent(
          LinkChildRequestEntity(nationalId: '30101010101010'),
        ),
      );

      expect(viewModel.state.link.data, ChildLinkCodeSent(verification));
      verifyNever(getChildren());
    },
  );

  test(
    'the code entered: linked, shown at once, the list asked again',
    () async {
      when(getChildren()).thenAnswer((_) async => const Success(data: [ereny]));
      viewModel.emit(const ChildrenState(children: BaseState.success([])));

      await viewModel.doAction(const ChildLinkVerifiedEvent(ereny));

      expect(viewModel.state.link.data, const ChildLinked(ereny));
      expect(viewModel.state.children.data, [ereny]);
      verify(getChildren()).called(1);
    },
  );

  group('the child picked, kept when the app closes', () {
    /// Ereny and her brother, saved from the last launch.
    const brother = ChildModel(
      studentId: 1203,
      name: 'mina ebram',
      nameAr: 'مينا ابرام',
      nationalId: '••••1203',
      relationship: 'father',
      access: 'active',
      grade: 'Second Primary',
      className: 'A',
      academicYear: '2026-2027',
    );

    setUp(() {
      when(getSaved()).thenAnswer((_) async => [ereny, brother]);
      when(
        getChildren(),
      ).thenAnswer((_) async => const Success(data: [ereny, brother]));
    });

    test('picked: kept for the next launch', () async {
      await viewModel.doAction(const SelectChildEvent(1203));

      expect(viewModel.state.selectedId, 1203);
      verify(saveSelected(1203)).called(1);
    });

    test('opened again: the one picked last shows, not the first', () async {
      when(getSelected()).thenAnswer((_) async => 1203);

      await viewModel.doAction(const LoadChildrenEvent());

      expect(viewModel.state.selectedChild, brother);
    });

    test('right after log in, too', () async {
      when(getSelected()).thenAnswer((_) async => 1203);

      await viewModel.doAction(const ShowSavedChildrenEvent());

      expect(viewModel.state.selectedChild, brother);
    });

    test('never picked: the first', () async {
      when(getSelected()).thenAnswer((_) async => null);

      await viewModel.doAction(const LoadChildrenEvent());

      expect(viewModel.state.selectedChild, ereny);
    });

    test('no longer on the account: the first', () async {
      when(getSelected()).thenAnswer((_) async => 4040);

      await viewModel.doAction(const LoadChildrenEvent());

      expect(viewModel.state.selectedChild, ereny);
    });

    test('one picked while it was read (a notification tapped): '
        'that one stands', () async {
      when(getSelected()).thenAnswer((_) async {
        // Picked while the phone was still reading the one kept.
        await viewModel.doAction(const SelectChildEvent(1202));
        return 1203;
      });

      await viewModel.doAction(const LoadChildrenEvent());

      expect(viewModel.state.selectedChild, ereny);
    });

    test("the phone can't keep it: still picked, nothing breaks", () async {
      when(saveSelected(any)).thenThrow(Exception('storage locked'));

      await viewModel.doAction(const SelectChildEvent(1203));

      expect(viewModel.state.selectedId, 1203);
    });
  });

  group('a child withdrawn', () {
    test('never the child shown while a brother is enrolled: picked or '
        'first, he shows instead', () async {
      viewModel.emit(
        ChildrenState(
          children: BaseState.success([monaWithdrawn, omarEnrolled]),
          selectedId: monaWithdrawn.studentId,
        ),
      );

      expect(viewModel.state.selectedChild, omarEnrolled);
      expect(viewModel.state.selectedIndex, 1);
    });

    test('all of them withdrawn: the first, as before', () {
      viewModel.emit(
        ChildrenState(children: BaseState.success([monaWithdrawn])),
      );

      expect(viewModel.state.selectedChild, monaWithdrawn);
    });

    test('the school says so: shown withdrawn at once, without the rest of '
        'theirs, kept so on the phone, and the list asked again', () async {
      final refreshed = [ereny.asWithdrawn(), omarEnrolled];
      when(getChildren()).thenAnswer((_) async => Success(data: refreshed));
      viewModel.emit(
        ChildrenState(
          children: BaseState.success([ereny, omarEnrolled]),
          selectedId: ereny.studentId,
        ),
      );
      final shown = <ChildrenState>[];
      final listening = viewModel.stream.listen(shown.add);

      await viewModel.doAction(ChildNotAvailableEvent(ereny.studentId));
      await listening.cancel();

      // Before the list came back: the page moved to her brother.
      expect(shown.first.children.data, [ereny.asWithdrawn(), omarEnrolled]);
      expect(shown.first.selectedChild, omarEnrolled);
      verify(markWithdrawn(ereny.studentId)).called(1);
      verify(getChildren()).called(1);
      expect(viewModel.state.children.data, refreshed);
    });

    test('naming no child: the list asked again, which says who', () async {
      when(
        getChildren(),
      ).thenAnswer((_) async => Success(data: [monaWithdrawn, omarEnrolled]));
      viewModel.emit(
        ChildrenState(children: BaseState.success([omarEnrolled])),
      );

      await viewModel.doAction(const ChildNotAvailableEvent(null));

      verifyNever(markWithdrawn(any));
      expect(viewModel.state.children.data, [monaWithdrawn, omarEnrolled]);
      expect(viewModel.state.selectedChild, omarEnrolled);
    });
  });
}
