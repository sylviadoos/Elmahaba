import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/base/result.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/network/child_not_available_notifier.dart';
import 'package:al_mahhaba_school/features/children/domain/entities/child_entity.dart';
import 'package:al_mahhaba_school/features/children/presentation/view_model/children_state.dart';
import 'package:al_mahhaba_school/features/children/presentation/view_model/children_view_model.dart';
import 'package:al_mahhaba_school/features/children/presentation/widgets/child_not_available_listener.dart';

import '../../../../helpers/result_dummy.dart';
import '../../../../helpers/test_app.dart';
import '../../children_fixtures.dart';
import '../../children_mocks.mocks.dart';

/// As the school sends it.
const _withdrawn = ServerException(
  statusCode: 404,
  code: ServerException.childNotAvailableCode,
  message: 'تم سحب هذا الطالب من المدرسة.',
  body: {
    'code': 'child_not_available',
    'message': 'تم سحب هذا الطالب من المدرسة.',
    'message_en': 'This student has been withdrawn from the school.',
  },
);

void main() {
  late ChildNotAvailableNotifier notifier;
  late MockGetChildrenUseCase getChildren;
  late MockMarkChildWithdrawnUseCase markWithdrawn;
  late ChildrenViewModel children;

  setUpAll(() => provideResultDummy<List<ChildEntity>>());

  setUp(() {
    notifier = ChildNotAvailableNotifier();
    getChildren = MockGetChildrenUseCase();
    markWithdrawn = MockMarkChildWithdrawnUseCase();
    when(getChildren()).thenAnswer(
      (_) async => Success(data: [ereny.asWithdrawn(), omarEnrolled]),
    );
    children =
        ChildrenViewModel(
          MockGetSavedChildrenUseCase(),
          getChildren,
          MockLinkChildUseCase(),
          MockGetSelectedChildUseCase(),
          MockSaveSelectedChildUseCase(),
          markWithdrawn,
        )..emit(
          ChildrenState(
            children: BaseState.success([ereny, omarEnrolled]),
            selectedId: ereny.studentId,
          ),
        );
  });

  tearDown(() async {
    await children.close();
    notifier.dispose();
  });

  Future<void> pumpApp(WidgetTester tester, {Locale? locale}) async {
    // Under the app's translations and messenger, as in `app.dart`.
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => ChildNotAvailableListener(
            notifier: notifier,
            child: const Scaffold(body: Text('Results')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider.value(
        value: children,
        child: TestApp(router: router, locale: locale ?? const Locale('ar')),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a page\'s requests about a withdrawn child: the school\'s '
      'words once, and the child shown withdrawn', (tester) async {
    await pumpApp(tester);

    // Results, homework and attendance, refused together.
    for (var i = 0; i < 3; i++) {
      notifier.report(
        ChildNotAvailable(studentId: ereny.studentId, exception: _withdrawn),
      );
    }
    await tester.pumpAndSettle();

    expect(find.text('تم سحب هذا الطالب من المدرسة.'), findsOneWidget);
    expect(children.state.selectedChild, omarEnrolled);
    verify(markWithdrawn(ereny.studentId)).called(1);
  });

  testWidgets('in English: the school\'s English words', (tester) async {
    await pumpApp(tester, locale: const Locale('en'));

    notifier.report(
      ChildNotAvailable(studentId: ereny.studentId, exception: _withdrawn),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('This student has been withdrawn from the school.'),
      findsOneWidget,
    );
  });
}
