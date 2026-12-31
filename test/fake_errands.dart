import 'dart:async';

import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/entities/server_clock.dart';
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart';
import 'package:gebha_driver/features/errands/domain/use_case/finish_errand_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/make_offer_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/read_server_clock_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/start_errand_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/take_lost_photo_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/take_proof_photo_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/upload_proof_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_errand_contact_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_errand_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_my_offer_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_my_offers_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_open_errands_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/withdraw_offer_use_case.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errand_action_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errand_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errands_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/my_offers_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/offer_errand_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/proof_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/server_clock_cubit.dart';

final DateTime serverNow = DateTime(2026, 12, 28, 12);

Errand errand(
  String id, {
  String? title,
  ErrandStatus status = ErrandStatus.open,
  int price = 12000,
  int revision = 1,
  int minutesAgo = 0,
  int? amount,
  DateTime? paymentDueAt,
  ErrandCloseReason? closeReason,
  bool isCash = false,
}) => Errand(
  id: id,
  title: title ?? 'طلب $id',
  description: 'محتاج حد يروح مكتب البريد',
  area: 'بنها',
  price: price,
  status: status,
  revision: revision,
  isCash: isCash,
  createdAt: serverNow.subtract(Duration(minutes: minutesAgo)),
  serviceAt: DateTime(2026, 12, 30, 17, 30),
  amount: amount,
  paymentDueAt: paymentDueAt,
  closeReason: closeReason,
);

MyOffer offer(
  String errandId, {
  OfferStatus status = OfferStatus.pending,
  int price = 12000,
  String? note,
  int minutesAgo = 0,
}) => MyOffer(
  errandId: errandId,
  price: price,
  status: status,
  note: note,
  createdAt: serverNow.subtract(Duration(minutes: minutesAgo)),
);

const ErrandContact contact = ErrandContact(
  name: 'محمد',
  phone: '00201001234567',
  address: 'شارع الجيش، بنها',
  position: GeoPosition(30.46, 31.18),
);

/// Holds the errands as the server does, and sends every change to who listens.
class FakeErrandsRepo implements ErrandsRepo {
  final _changes = StreamController<void>.broadcast(sync: true);

  /// What this driver may read.
  Map<String, Errand> errands = {};
  Map<String, MyOffer> offers = {};

  int pageSize = 20;
  String? listError;

  /// Never answers while true.
  bool isSilent = false;

  String? actionError;
  final List<Object> actions = [];
  int contactReads = 0;

  void change(void Function() edit) {
    edit();
    _changes.add(null);
  }

  Stream<ResultApi<T>> _watch<T>(T Function() read) {
    if (isSilent) return StreamController<ResultApi<T>>().stream;
    ResultApi<T> result() => switch (listError) {
      final error? => AppError(error),
      null => Success(read()),
    };
    late final StreamController<ResultApi<T>> controller;
    StreamSubscription<void>? changes;
    controller = StreamController(
      sync: true,
      onListen: () {
        scheduleMicrotask(() => controller.add(result()));
        changes = _changes.stream.listen((_) => controller.add(result()));
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  LivePage<T> _page<T>(
    Iterable<T> all,
    DateTime? Function(T) createdAt,
    DateTime? after,
  ) {
    final sorted = [
      for (final item in all)
        if (after == null || createdAt(item)!.isBefore(after)) item,
    ]..sort((a, b) => createdAt(b)!.compareTo(createdAt(a)!));
    final items = sorted.take(pageSize).toList();
    return LivePage(
      items: items,
      lastAt: items.isEmpty ? null : createdAt(items.last),
      isFull: items.length == pageSize,
    );
  }

  @override
  Stream<ResultApi<LivePage<Errand>>> watchOpen({DateTime? after}) => _watch(
    () => _page(
      errands.values.where((errand) => errand.status == ErrandStatus.open),
      (errand) => errand.createdAt,
      after,
    ),
  );

  @override
  Stream<ResultApi<LivePage<MyOffer>>> watchMyOffers({DateTime? after}) =>
      _watch(() => _page(offers.values, (offer) => offer.createdAt, after));

  @override
  Stream<ResultApi<Errand?>> watchErrand(String errandId) =>
      _watch(() => errands[errandId]);

  @override
  Stream<ResultApi<MyOffer?>> watchMyOffer(String errandId) =>
      _watch(() => offers[errandId]);

  @override
  Stream<ResultApi<ErrandContact?>> watchContact(String errandId) {
    contactReads++;
    return _watch(() => contact);
  }

  ResultApi<T> _act<T>(Object action, T answer) {
    actions.add(action);
    if (actionError case final error?) return AppError(error);
    return Success(answer);
  }

  @override
  Future<ResultApi<void>> makeOffer(OfferForm form) async => _act(form, null);

  @override
  Future<ResultApi<void>> withdrawOffer(String errandId) async =>
      _act(('withdraw', errandId), null);

  @override
  Future<ResultApi<void>> start(String errandId) async =>
      _act(('start', errandId), null);

  /// What `finishErrand` answers, one for each call. It succeeds when empty.
  final List<ResultApi<bool>> finishAnswers = [];

  @override
  Future<ResultApi<bool>> finish(
    String errandId, {
    required String photo,
    String? note,
  }) async {
    actions.add(('finish', errandId, photo, note));
    return finishAnswers.isEmpty
        ? const Success(true)
        : finishAnswers.removeAt(0);
  }

  /// The next photo of the camera. Null when the driver goes back.
  ResultApi<String?> photo = const Success('photo-1.jpg');
  ResultApi<String?> lost = const Success(null);

  @override
  Future<ResultApi<String?>> takePhoto() async => photo;

  @override
  Future<ResultApi<String?>> takeLostPhoto() async => lost;

  final List<String> uploads = [];

  /// Fails the next upload when not null.
  String? uploadError;

  /// The upload waits for this when not null.
  Completer<void>? uploadGate;

  @override
  Future<ResultApi<String>> uploadProof(
    String errandId,
    String filePath, {
    void Function(double progress)? onProgress,
  }) async {
    uploads.add(filePath);
    onProgress?.call(0.5);
    await uploadGate?.future;
    if (uploadError case final error?) {
      uploadError = null;
      return AppError(error);
    }
    return Success('errands/$errandId/proof/${uploads.length}.jpg');
  }

  @override
  Future<ResultApi<ServerClock>> readClock() async =>
      Success(ServerClock(serverNow, () => Duration.zero));
}

ProofCubit proofCubitOf(ErrandsRepo repo) => ProofCubit(
  TakeProofPhotoUseCase(repo),
  TakeLostPhotoUseCase(repo),
  UploadProofUseCase(repo),
  FinishErrandUseCase(repo),
);

void registerErrands(ErrandsRepo repo) {
  serviceLocator
    ..registerFactory(() => ErrandsCubit(WatchOpenErrandsUseCase(repo)))
    ..registerFactory(() => MyOffersCubit(WatchMyOffersUseCase(repo)))
    ..registerFactory(() => OfferErrandCubit(WatchErrandUseCase(repo)))
    ..registerFactory(
      () => ErrandCubit(
        WatchErrandUseCase(repo),
        WatchMyOfferUseCase(repo),
        WatchErrandContactUseCase(repo),
      ),
    )
    ..registerFactory(
      () => ErrandActionCubit(
        MakeOfferUseCase(repo),
        WithdrawOfferUseCase(repo),
        StartErrandUseCase(repo),
      ),
    )
    ..registerFactory(() => proofCubitOf(repo))
    ..registerFactory(() => ServerClockCubit(ReadServerClockUseCase(repo)));
}
