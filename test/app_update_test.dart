import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_theme.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/features/app_update/data/repo/app_update_data_source_imp.dart';
import 'package:gebha_driver/features/app_update/data/repo/app_update_repo_imp.dart';
import 'package:gebha_driver/features/app_update/domain/entities/app_update.dart';
import 'package:gebha_driver/features/app_update/domain/repo/app_update_data_source_interface.dart';
import 'package:gebha_driver/features/app_update/domain/use_case/check_app_update_use_case.dart';
import 'package:gebha_driver/features/app_update/domain/use_case/download_app_update_use_case.dart';
import 'package:gebha_driver/features/app_update/presentation/view/widget/app_update_notice.dart';
import 'package:gebha_driver/features/app_update/presentation/view_model/app_update_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class _FakeDataSource implements AppUpdateDataSource {
  AppUpdate answer = AppUpdate.upToDate;
  Object? checkError;
  Object? downloadError;

  /// Set to hold the download until it completes.
  Completer<void>? downloading;

  /// False while Shorebird is still downloading the update by itself.
  bool downloadInstalls = true;
  int? next;
  int checks = 0;
  int downloads = 0;

  @override
  Future<AppUpdate> check() async {
    checks++;
    if (checkError case final error?) throw error;
    return answer;
  }

  @override
  Future<void> download() async {
    downloads++;
    await downloading?.future;
    if (downloadError case final error?) throw error;
    if (downloadInstalls) next = 1;
  }

  @override
  Future<UpdateNumbers> numbers() async => (current: null, next: next);
}

/// What the package answers in a build with Shorebird.
class _FakeUpdater implements ShorebirdUpdater {
  _FakeUpdater(this.status);

  final UpdateStatus status;
  int updates = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<UpdateStatus> checkForUpdate({UpdateTrack? track}) async => status;

  @override
  Future<void> update({UpdateTrack? track}) async => updates++;

  @override
  Future<Patch?> readCurrentPatch() async => const Patch(number: 2);

  @override
  Future<Patch?> readNextPatch() async => const Patch(number: 3);
}

Matcher _succeeds(AppUpdate update) =>
    isA<SuccessState<AppUpdate>>().having((s) => s.data, 'data', update);

void main() {
  late _FakeDataSource source;

  AppUpdateCubit createCubit([AppUpdateDataSource? dataSource]) {
    final repo = AppUpdateRepoImpl(dataSource ?? source);
    final cubit = AppUpdateCubit(
      CheckAppUpdateUseCase(repo),
      DownloadAppUpdateUseCase(repo),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() => source = _FakeDataSource());

  group('AppUpdateCubit', () {
    test('an update that is found is downloaded and made ready', () async {
      source.answer = AppUpdate.downloading;
      final cubit = createCubit();
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<LoadingState>(),
          _succeeds(AppUpdate.downloading),
          _succeeds(AppUpdate.ready),
        ]),
      );
      await cubit.check();
      await states;
      expect(source.downloads, 1);

      // Nothing is left to do until the app starts again.
      await cubit.check();
      expect(source.checks, 1);
    });

    test('one that Shorebird already downloaded is ready at once', () async {
      source.answer = AppUpdate.ready;
      final cubit = createCubit();
      await cubit.check();
      expect(cubit.state, _succeeds(AppUpdate.ready));
      expect(source.downloads, 0);
    });

    test('without an update it asks again only after a while', () async {
      var time = DateTime(2027);
      final cubit = createCubit()..now = () => time;
      await cubit.check();
      expect(cubit.state, _succeeds(AppUpdate.upToDate));
      expect(source.downloads, 0);

      await cubit.check();
      expect(source.checks, 1);
      time = time.add(AppUpdateCubit.checkAgainAfter);
      await cubit.check();
      expect(source.checks, 2);
    });

    test('a check that fails offline is repeated later', () async {
      source.checkError = Exception('offline');
      final cubit = createCubit();
      await cubit.check();
      expect(cubit.state, isA<ErrorState>());
      expect(cubit.takeNotice(), isFalse);

      source.checkError = null;
      await cubit.check();
      expect(cubit.state, _succeeds(AppUpdate.upToDate));
    });

    test('a failed download is repeated later', () async {
      source
        ..answer = AppUpdate.downloading
        ..downloadError = const UpdateException(
          message: 'offline',
          reason: UpdateFailureReason.unknown,
        );
      final cubit = createCubit();
      await cubit.check();
      expect(cubit.state, isA<ErrorState>());

      source.downloadError = null;
      await cubit.check();
      expect(cubit.state, _succeeds(AppUpdate.ready));
      expect(source.downloads, 2);
    });

    test('a second check does not start while one is running', () async {
      source
        ..answer = AppUpdate.downloading
        ..downloading = Completer();
      final cubit = createCubit();
      final first = cubit.check();
      await cubit.check();
      await pumpEventQueue();
      await cubit.check();
      source.downloading!.complete();
      await first;
      expect((source.checks, source.downloads), (1, 1));
    });

    test('closing it during a download is safe', () async {
      source
        ..answer = AppUpdate.downloading
        ..downloading = Completer();
      final cubit = createCubit();
      final check = cubit.check();
      await pumpEventQueue();
      await cubit.close();
      source.downloading!.complete();
      await check;
    });
  });

  group('a download that Shorebird runs by itself', () {
    testWidgets('is waited for', (tester) async {
      source
        ..answer = AppUpdate.downloading
        ..downloadInstalls = false;
      final cubit = createCubit();
      unawaited(cubit.check());
      await tester.pump(const Duration(seconds: 7));
      expect(cubit.state, _succeeds(AppUpdate.downloading));

      source.next = 1;
      await tester.pump(const Duration(seconds: 5));
      expect(cubit.state, _succeeds(AppUpdate.ready));
    });

    testWidgets('is a failure when it never arrives', (tester) async {
      source
        ..answer = AppUpdate.downloading
        ..downloadInstalls = false;
      final cubit = createCubit();
      unawaited(cubit.check());
      for (var second = 0; second < 125; second++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(cubit.state, isA<ErrorState>());
    });
  });

  group('AppUpdateDataSourceImpl', () {
    test('does nothing in a build without Shorebird', () async {
      // The real package: tests do not run on Shorebird's engine.
      final dataSource = AppUpdateDataSourceImpl();
      expect(await dataSource.check(), AppUpdate.unavailable);
      expect(await dataSource.numbers(), (current: null, next: null));
      await dataSource.download();

      final cubit = createCubit(dataSource);
      await cubit.check();
      expect(cubit.state, _succeeds(AppUpdate.unavailable));
      expect(cubit.takeNotice(), isFalse);
    });

    test('translates the answers of the package', () async {
      for (final (status, update) in [
        (UpdateStatus.unavailable, AppUpdate.unavailable),
        (UpdateStatus.upToDate, AppUpdate.upToDate),
        (UpdateStatus.outdated, AppUpdate.downloading),
        (UpdateStatus.restartRequired, AppUpdate.ready),
      ]) {
        final updater = _FakeUpdater(status);
        final dataSource = AppUpdateDataSourceImpl.withUpdater(updater);
        expect(await dataSource.check(), update);
        expect(await dataSource.numbers(), (current: 2, next: 3));
        await dataSource.download();
        expect(updater.updates, 1);
      }
    });
  });

  group('AppUpdateNotice', () {
    Future<void> pumpHome(WidgetTester tester, AppUpdateCubit? cubit, Key key) {
      final app = MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: AppUpdateNotice(
          key: key,
          child: const Scaffold(body: Text('home')),
        ),
      );
      return tester.pumpWidget(
        cubit == null ? app : BlocProvider.value(value: cubit, child: app),
      );
    }

    Future<void> waitForToastToLeave(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(AppToastCard), findsNothing);
    }

    testWidgets('shows once when the update becomes ready', (tester) async {
      source.answer = AppUpdate.downloading;
      final cubit = createCubit();
      await pumpHome(tester, cubit, const ValueKey(1));
      expect(find.byType(AppToastCard), findsNothing);

      await cubit.check();
      await tester.pumpAndSettle();
      expect(find.byType(AppToastCard), findsOneWidget);
      expect(find.textContaining('تحديث جديد جاهز'), findsOneWidget);
      await waitForToastToLeave(tester);

      // Home opens again, as after signing out and in.
      await pumpHome(tester, cubit, const ValueKey(2));
      await tester.pumpAndSettle();
      expect(find.byType(AppToastCard), findsNothing);
    });

    testWidgets('shows an update that was ready before home', (tester) async {
      source.answer = AppUpdate.ready;
      final cubit = createCubit();
      await cubit.check();
      await pumpHome(tester, cubit, const ValueKey(1));
      await tester.pumpAndSettle();
      expect(find.byType(AppToastCard), findsOneWidget);
      await waitForToastToLeave(tester);
    });

    testWidgets('waits until the app is in front', (tester) async {
      source.answer = AppUpdate.ready;
      final cubit = createCubit();
      await pumpHome(tester, cubit, const ValueKey(1));
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await cubit.check();
      await tester.pump();
      expect(find.byType(AppToastCard), findsNothing);

      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
      expect(find.byType(AppToastCard), findsOneWidget);
      await waitForToastToLeave(tester);
    });

    testWidgets('is silent about a failure', (tester) async {
      source.checkError = Exception('offline');
      final cubit = createCubit();
      await pumpHome(tester, cubit, const ValueKey(1));
      await cubit.check();
      await tester.pumpAndSettle();
      expect(find.byType(AppToastCard), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('does nothing without the cubit', (tester) async {
      await pumpHome(tester, null, const ValueKey(1));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });
  });
}
