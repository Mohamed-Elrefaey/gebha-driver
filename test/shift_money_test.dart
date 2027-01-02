import 'package:gebha_driver/features/fleet/data/model/driver_score_dto.dart';
import 'package:gebha_driver/features/fleet/domain/entities/driver_score.dart';

import 'dart:async';
import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/fleet_session.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_record_dto.dart';
import 'package:gebha_driver/features/fleet/data/model/shift_task_dto.dart';
import 'package:gebha_driver/features/fleet/data/repo/shift_task_outbox_imp.dart';
import 'package:gebha_driver/features/fleet/data/repo/shift_task_repo_imp.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_money.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_records.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_task.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/repo/expense_camera_interface.dart';
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_data_source_interface.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/expense_form_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_money_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/statements_screen.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/driver_order_card.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_fleet.dart';
import 'fakes.dart';

class _Outbox extends DeviceShiftTaskOutbox {
  _Outbox(this._home);

  final Directory _home;

  @override
  Future<Directory> home() async => _home;
}

class _Session extends FakeSession {
  String? shiftId = 's1';

  @override
  FleetSession? get fleet => switch (shiftId) {
    final id? => FleetSession(shiftId: id, sessionId: 'n1'),
    null => null,
  };
}

class _Camera implements ExpenseCamera {
  @override
  Future<String?> take(String shiftId, ExpensePhotoKind kind) async => null;

  @override
  Future<(ExpensePhotoKind, String, DateTime)?> takeLost(
    String shiftId,
  ) async => null;
}

/// Does each request once, like the server.
class _Server implements ShiftTaskDataSource {
  final List<String> uploads = [];
  final List<ShiftTask> calls = [];
  final Set<String> done = {};
  Object? error;

  /// The server does the work, but the phone never hears.
  bool losesAnswer = false;

  @override
  Future<UploadProof> upload(
    TaskPhoto photo, {
    required String shiftId,
    required String filePath,
  }) async {
    uploads.add(photo.id);
    return UploadProof(path: 'fleet/${photo.id}', version: 7, signature: 's');
  }

  @override
  Future<void> send(ShiftTask task) async {
    calls.add(task);
    if (error case final error?) throw error;
    done.add(task.requestId);
    if (losesAnswer) throw const SocketException('lost');
  }
}

FirebaseFunctionsException _refused(Map<String, Object?> details) =>
    FirebaseFunctionsException(
      message: 'refused',
      code: 'failed-precondition',
      details: details,
    );

void main() {
  group('the queue', () {
    late Directory home;
    late _Session session;
    late _Server server;
    late ShiftTaskRepoImpl repo;

    /// Closing the app keeps only what is on the disk.
    void reopen() =>
        repo = ShiftTaskRepoImpl(session, _Outbox(home), server, _Camera());

    setUp(() async {
      home = await Directory.systemTemp.createTemp('home');
      addTearDown(() => home.delete(recursive: true));
      session = _Session();
      server = _Server();
      reopen();
    });

    Future<List<ShiftTask>> tasks() async =>
        (await repo.getAll() as Success<List<ShiftTask>>).data;

    ShiftTask expense() {
      final file = File('${home.path}/fleet_outbox/s1/p1.jpg')
        ..createSync(recursive: true)
        ..writeAsStringSync('p1');
      expect(file.existsSync(), isTrue);
      return ShiftTask(
        kind: TaskKind.expense,
        expenseType: ExpenseType.fuel,
        amount: 10000,
        litres: 5.5,
        odometerKm: 44800,
        noBeforePhotoReason: 'نسيت',
        photos: [
          TaskPhoto(
            id: 'p1',
            kind: ExpensePhotoKind.pump,
            file: 'p1.jpg',
            takenAt: DateTime(2027),
            location: const GeoPosition(30.46, 31.18),
          ),
        ],
      );
    }

    const deposit = ShiftTask(kind: TaskKind.deposit, amount: 500);

    test('work without a network is sent once, with the same id', () async {
      server.losesAnswer = true;
      await repo.add(expense());
      await repo.add(deposit);
      expect(await repo.send(), isA<AppError<void>>());
      expect(await tasks(), hasLength(2));

      reopen();
      server.losesAnswer = false;
      expect(await repo.send(), isA<Success<void>>());

      expect(await tasks(), isEmpty);
      expect(server.done, hasLength(2));
      expect(server.calls.map((task) => task.requestId).toSet(), hasLength(2));
      expect(server.calls, hasLength(3));
      expect(server.calls.first.kind, TaskKind.expense);
      expect(server.uploads, ['p1'], reason: 'uploaded only once');
      expect(File('${home.path}/fleet_outbox/s1/p1.jpg').existsSync(), isFalse);
    });

    test('two sends at once do the work once', () async {
      await repo.add(deposit);
      await Future.wait([repo.send(), repo.send()]);
      expect(server.calls, hasLength(1));
    });

    test('what the server refuses waits for the driver', () async {
      server.error = _refused({'reason': 'approval-needed', 'above': 30000});
      await repo.add(expense());
      expect(await repo.send(), isA<Success<void>>());
      final task = (await tasks()).single;
      expect(task.refusal, TaskRefusal.approvalNeeded);
      expect(task.refusalValue, 30000);

      server.error = null;
      await repo.send();
      expect(server.calls, hasLength(1), reason: 'not sent again by itself');

      await repo.remove(task.requestId);
      expect(await tasks(), isEmpty);
    });

    test('a reading that the driver confirms is another request', () async {
      server.error = _refused({'reason': 'odometer-jump', 'lastKm': 44700});
      await repo.add(expense());
      await repo.send();
      final refused = (await tasks()).single;

      server.error = null;
      await repo.confirmJump(refused.requestId);
      await repo.send();

      final sent = server.calls.last;
      expect(sent.confirmedJump, isTrue);
      expect(sent.requestId, isNot(refused.requestId));
      expect(sent.photos.single.proof, isNotNull);
      expect(server.uploads, ['p1']);
      expect(await tasks(), isEmpty);
    });

    test('nothing of a shift is sent for another one', () async {
      await repo.add(deposit);
      session.shiftId = 's2';
      await repo.send();
      expect(server.calls, isEmpty);
      session.shiftId = null;
      expect(await repo.add(deposit), isA<AppError<void>>());
    });

    test('the server gets what the contract says', () async {
      await repo.add(expense());
      await repo.add(
        const ShiftTask(
          kind: TaskKind.emergency,
          emergency: EmergencyKind.theft,
          note: '',
          location: GeoPosition(30.4, 31.1),
        ),
      );
      await repo.add(
        const ShiftTask(
          kind: TaskKind.approval,
          expenseType: ExpenseType.tyres,
          amount: 700,
          note: 'كاوتش',
        ),
      );
      await repo.send();
      final [spent, emergency, approval] = server.calls;

      expect(ShiftTaskDto.function(spent.kind), 'addShiftExpense');
      final body = ShiftTaskDto.toServer(spent);
      expect(body.keys.toSet(), {
        'requestId',
        'amount',
        'type',
        'litres',
        'odometerKm',
        'noBeforePhotoReason',
        'photos',
      });
      expect((body['photos']! as List).single, {
        'photoId': 'p1',
        'kind': 'pump',
        'takenAt': DateTime(2027).millisecondsSinceEpoch,
        'location': {'latitude': 30.46, 'longitude': 31.18},
        'path': 'fleet/p1',
        'version': 7,
        'signature': 's',
      });
      expect(ShiftTaskDto.toServer(emergency), {
        'requestId': emergency.requestId,
        'kind': 'theft',
        'location': {'latitude': 30.4, 'longitude': 31.1},
      });
      expect(ShiftTaskDto.toServer(approval), {
        'requestId': approval.requestId,
        'type': 'tyres',
        'amount': 700,
        'note': 'كاوتش',
      });
    });
  });

  test('the sums are read as the server answers them', () {
    final read = ShiftRecordDto.money({
      'sums': {
        'openingFloat': 1,
        'cashFares': 2,
        'walletFares': 3,
        'cashFees': 4,
        'cashDiscounts': 5,
        'goodsCollected': 6,
        'goodsPaid': 7,
        'driverFuel': 8,
        'driverOtherExpenses': 9,
        'deposited': 10,
      },
      'result': {'expectedCash': 11, 'driverShare': 12, 'settlement': -1},
      'cashLimit': null,
      'cashState': 'near',
      'pendingExpenses': 1,
      'pendingDeposits': 0,
      'isConfirmed': false,
    });
    expect(read.fuel, 8);
    expect(read.settlement, -1);
    expect(read.cashLimit, isNull);
    expect(read.cashState, CashState.near);
    expect(
      () => ShiftRecordDto.money({'sums': <String, Object?>{}, 'result': {}}),
      throwsA(isA<TypeError>()),
    );
  });

  test('a score is read as the server answers it', () {
    final [score] = DriverScoreDto.fromAnswer({
      'scores': [
        {
          'month': '2027-01',
          'score': null,
          'orders': 3,
          'details': {
            'punctuality': {'weight': 25, 'percent': 80},
            'rating': {'weight': 25, 'percent': null},
          },
          'status': 'suggested',
          'bonus': null,
        },
      ],
    });
    expect(score.score, isNull);
    expect(score.bonus, isNull);
    expect(score.parts[ScorePart.punctuality], 80);
    expect(score.parts[ScorePart.rating], isNull);
  });

  test('the smallest approval that covers the amount is used', () {
    ShiftRecord approval(String id, int amount, [RecordStatus? status]) =>
        ShiftRecord(
          id: id,
          amount: amount,
          type: ExpenseType.tyres,
          status: status ?? RecordStatus.approved,
        );
    final records = ShiftRecords(
      approvals: [
        approval('big', 900),
        approval('fits', 500),
        approval('small', 100),
        approval('waiting', 400, RecordStatus.pending),
      ],
    );
    expect(records.approvalFor(ExpenseType.tyres, 400), 'fits');
    expect(records.approvalFor(ExpenseType.tyres, 400, used: {'fits'}), 'big');
    expect(records.approvalFor(ExpenseType.fuel, 400), isNull);
  });

  group('the screens', () {
    late DriverHarness app;

    setUp(() => app = DriverHarness());
    tearDown(serviceLocator.reset);

    Future<void> open(WidgetTester tester) =>
        app.open(tester, access: AccountAccess.fleetDriver);

    Future<void> tapText(WidgetTester tester, String text) async {
      final found = find.text(text).last;
      await tester.ensureVisible(found);
      await tester.pumpAndSettle();
      await tester.tap(found);
      await tester.pumpAndSettle();
    }

    Future<void> openMoney(WidgetTester tester) async {
      await tapText(tester, 'الكاش والمصاريف');
      expect(find.byType(ShiftMoneyScreen), findsOneWidget);
    }

    testWidgets('the shift shows its cash, and warns at the limit', (
      tester,
    ) async {
      app.fleetDay.sums = const Success(
        ShiftMoney(
          openingFloat: 0,
          cashFares: 0,
          walletFares: 0,
          cashFees: 0,
          cashDiscounts: 0,
          goodsCollected: 0,
          goodsPaid: 0,
          fuel: 0,
          otherExpenses: 0,
          deposited: 0,
          expectedCash: 14500,
          driverShare: 0,
          settlement: 14500,
          cashState: CashState.full,
        ),
      );
      await open(tester);
      expect(find.text('وصلت حد الكاش'), findsOneWidget);
      expect(find.textContaining('145'), findsOneWidget);
    });

    testWidgets('the driver confirms the numbers that they see', (
      tester,
    ) async {
      app.shifts.move(ShiftStatus.settling);
      await open(tester);
      await openMoney(tester);
      await tapText(tester, 'أأكد الأرقام دي');
      expect(app.fleetDay.confirmed.single.settlement, money.settlement);
    });

    testWidgets('no confirming while something is not in the sums', (
      tester,
    ) async {
      app.shifts.move(ShiftStatus.settling);
      app.fleetTasks
        ..sendError = 'مفيش نت'
        ..tasks.add(const ShiftTask(kind: TaskKind.deposit, amount: 500));
      await open(tester);
      await openMoney(tester);
      await tapText(tester, 'أأكد الأرقام دي');
      expect(app.fleetDay.confirmed, isEmpty);
    });

    testWidgets('cash is handed in through the queue', (tester) async {
      await open(tester);
      await openMoney(tester);
      await tapText(tester, 'سلّم كاش');
      await tester.enterText(find.byType(TextField), '50');
      await tapText(tester, 'ابعت الطلب');
      final task = app.fleetTasks.added.single;
      expect((task.kind, task.amount), (TaskKind.deposit, 5000));
    });

    testWidgets('an expense needs its amount and photos', (tester) async {
      await open(tester);
      await openMoney(tester);
      await tapText(tester, 'سجّل مصروف');
      expect(find.byType(ExpenseFormScreen), findsOneWidget);
      await tapText(tester, 'غسيل');
      await tapText(tester, 'ابعت المصروف');
      expect(app.fleetTasks.added, isEmpty);

      await tester.enterText(find.byType(TextField).first, '30');
      await tapText(tester, 'الإيصال');
      await tapText(tester, 'ابعت المصروف');
      final task = app.fleetTasks.added.single;
      expect(task.expenseType, ExpenseType.wash);
      expect(task.amount, 3000);
      expect(task.photos.single.kind, ExpensePhotoKind.receipt);
      expect(find.byType(ShiftMoneyScreen), findsOneWidget);
    });

    testWidgets('an emergency is reported', (tester) async {
      await open(tester);
      await tapText(tester, 'بلّغ عن طوارئ');
      await tapText(tester, 'حادثة');
      await tapText(tester, 'ابعت البلاغ');
      final task = app.fleetTasks.added.single;
      expect(task.emergency, EmergencyKind.accident);
    });

    testWidgets('an order of the shift can be given back before it starts', (
      tester,
    ) async {
      const order = DriverOrder(
        id: '1',
        number: 7,
        type: OrderType.send,
        status: OrderStatus.accepted,
      );
      app.fleetDay.orders = const [order];
      app.orders.mine = {order.id: order};
      await open(tester);
      await tester.ensureVisible(find.byType(DriverOrderCard));
      await tester.tap(find.byType(DriverOrderCard));
      await tester.pumpAndSettle();
      await tapText(tester, 'ارفض الطلب');
      await tester.enterText(find.byType(TextField), 'المركبة عطلانة');
      await tapText(tester, 'ارفض الطلب');
      final (orderId, reason, _) = app.fleetDay.refused.single;
      expect((orderId, reason), ('1', 'المركبة عطلانة'));
    });

    for (final (mode, locale) in screenVariants) {
      final name = '${mode.name} ${locale.languageCode}';
      testWidgets('the money screens fit at 320 px, $name', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        app.fleetDay
          ..scores = const Success([
            DriverScore(
              month: '2027-01',
              orders: 40,
              score: 87,
              parts: {ScorePart.punctuality: 90, ScorePart.rating: null},
            ),
          ])
          ..records = const ShiftRecords(
            expenses: [
              ShiftRecord(
                id: 'e1',
                amount: 12345,
                type: ExpenseType.maintenance,
                status: RecordStatus.rejected,
                reason: 'الإيصال مش واضح خالص ومحتاج يتصور تاني',
              ),
            ],
          )
          ..statements = const Statements(
            months: [
              MonthStatement(
                month: '2027-01',
                salary: 100000,
                bonus: 0,
                carried: -6000,
                total: 94000,
                sharesPaid: 24000,
                shiftCount: 20,
                isPaid: true,
                paymentReference: '123456789',
              ),
            ],
            shifts: [
              ShiftSettlementRecord(
                day: '2027-01-01',
                isCorrection: false,
                sharePaid: 24000,
                carried: -6000,
                received: 20000,
              ),
            ],
          );
        app.fleetTasks
          ..sendError = 'مفيش نت'
          ..tasks.add(const ShiftTask(kind: TaskKind.deposit, amount: 500));
        await app.open(
          tester,
          access: AccountAccess.fleetDriver,
          theme: mode,
          language: locale,
        );
        final context = tester.element(find.byType(Scaffold).first);
        for (final route in [
          AppRoutes.shiftMoney,
          AppRoutes.shiftExpense,
          AppRoutes.shiftStatements,
        ]) {
          unawaited(Navigator.pushNamed(context, route));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: route);
          Navigator.pop(context);
          await tester.pumpAndSettle();
        }
        expect(find.byType(StatementsScreen), findsNothing);
      });
    }
  });
}
