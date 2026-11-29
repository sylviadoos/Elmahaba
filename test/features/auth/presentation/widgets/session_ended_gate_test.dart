import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:al_mahhaba_school/config/l10n/translations/app_localizations.dart';
import 'package:al_mahhaba_school/config/theme/app_theme.dart';
import 'package:al_mahhaba_school/core/base/base_state.dart';
import 'package:al_mahhaba_school/core/error/app_exception.dart';
import 'package:al_mahhaba_school/core/network/session_ended_notifier.dart';
import 'package:al_mahhaba_school/core/widgets/screen_util_scope.dart';
import 'package:al_mahhaba_school/features/auth/domain/entities/parent_entity.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_state.dart';
import 'package:al_mahhaba_school/features/auth/presentation/view_model/parent_view_model.dart';
import 'package:al_mahhaba_school/features/auth/presentation/widgets/session_ended_gate.dart';

import '../../../../helpers/test_app.dart';
import '../../auth_fixtures.dart' show parent;
import 'session_ended_gate_test.mocks.dart';

@GenerateNiceMocks([MockSpec<ParentViewModel>()])
void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  late MockParentViewModel parentViewModel;
  late StreamController<ParentState> parentChanges;
  late SessionEndedNotifier sessionEnded;

  const visitor = BaseState<ParentEntity>.initial();
  final signedIn = BaseState.success(parent);
  const replaced = UnauthorizedException(isSessionReplaced: true);

  setUp(() {
    sessionEnded = SessionEndedNotifier();
    parentViewModel = MockParentViewModel();
    parentChanges = StreamController.broadcast();
    addTearDown(parentChanges.close);
    when(parentViewModel.stream).thenAnswer((_) => parentChanges.stream);
  });

  void becomes(ParentState state) {
    when(parentViewModel.state).thenReturn(state);
    parentChanges.add(state);
  }

  /// The app on [page] (Home, Chat…), [who] using it.
  Future<void> pumpApp(
    WidgetTester tester, {
    required ParentState who,
    String page = 'Home',
  }) async {
    tester.usePhoneScreen();
    when(parentViewModel.state).thenReturn(who);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: Center(child: Text(page))),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ScreenUtilScope(
        child: BlocProvider<ParentViewModel>.value(
          value: parentViewModel,
          // Under ScreenUtilScope: the theme's sizes use `.r` and `.sp`.
          child: Builder(
            builder: (_) => MaterialApp.router(
              theme: AppTheme.light(const Locale('en')),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
              builder: (context, child) => SessionEndedGate(
                sessionEnded: sessionEnded,
                router: router,
                child: child!,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool shown(WidgetTester tester) =>
      find.text(en.sessionReplaced).hitTestable().evaluate().isNotEmpty;

  testWidgets('signed in: nothing until the server stops taking the session', (
    tester,
  ) async {
    await pumpApp(tester, who: signedIn);

    expect(find.text('Home').hitTestable(), findsOneWidget);
    expect(shown(tester), isFalse);
  });

  for (final page in ['Home', 'Chat', 'Results']) {
    testWidgets('logged in on another phone: why, and "Log out", over $page', (
      tester,
    ) async {
      await pumpApp(tester, who: signedIn, page: page);

      sessionEnded.report(replaced);
      await tester.pumpAndSettle();

      expect(shown(tester), isTrue);
      expect(find.text(en.logout).hitTestable(), findsOneWidget);
      // The page under it can't be reached.
      expect(find.text(page).hitTestable(), findsNothing);
    });
  }

  testWidgets('a visitor, or on the way to Log in: never', (tester) async {
    await pumpApp(tester, who: visitor);

    sessionEnded.report(replaced);
    await tester.pumpAndSettle();

    expect(shown(tester), isFalse);
  });

  testWidgets('signed out, or another parent in: the old reason is gone', (
    tester,
  ) async {
    await pumpApp(tester, who: signedIn);
    sessionEnded.report(replaced);
    await tester.pumpAndSettle();

    becomes(visitor);
    await tester.pumpAndSettle();

    expect(sessionEnded.value, isNull);
    expect(shown(tester), isFalse);
  });
}
