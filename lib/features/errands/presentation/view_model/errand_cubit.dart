import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand.dart';
import 'package:gebha_driver/features/errands/domain/entities/errand_contact.dart';
import 'package:gebha_driver/features/errands/domain/entities/my_offer.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_errand_contact_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_errand_use_case.dart';
import 'package:gebha_driver/features/errands/domain/use_case/watch_my_offer_use_case.dart';
import 'package:injectable/injectable.dart';

/// One errand as this driver may see it.
class ErrandView {
  const ErrandView({
    required this.errand,
    required this.offer,
    this.contact,
    this.contactError,
  });

  /// Null when the driver may no longer read it.
  final Errand? errand;
  final MyOffer? offer;

  /// Null before the payment, and while it is being read.
  final ErrandContact? contact;
  final String? contactError;
}

/// The state is null until [load] is called.
@injectable
class ErrandCubit extends Cubit<BaseState<ErrandView>?> {
  ErrandCubit(this._watchErrand, this._watchOffer, this._watchContact)
    : super(null);

  final WatchErrandUseCase _watchErrand;
  final WatchMyOfferUseCase _watchOffer;
  final WatchErrandContactUseCase _watchContact;

  final List<StreamSubscription<void>> _subscriptions = [];
  StreamSubscription<void>? _contactSubscription;

  // Null until the stream sends its first value.
  ResultApi<Errand?>? _errand;
  ResultApi<MyOffer?>? _offer;
  ResultApi<ErrandContact?>? _contact;

  /// Starts listening, or starts again on a retry.
  void load(String errandId) {
    _cancel();
    _errand = null;
    _offer = null;
    emit(const LoadingState());
    _subscriptions.addAll([
      _watchErrand(errandId).listen((result) {
        _errand = result;
        _followContact(errandId, result);
        _show();
      }),
      _watchOffer(errandId).listen((result) {
        _offer = result;
        _show();
      }),
    ]);
  }

  /// The contact is read only while the rules allow it.
  void _followContact(String errandId, ResultApi<Errand?> result) {
    final allowed = switch (result) {
      Success(data: final errand?) => errand.status.showsContact,
      _ => false,
    };
    if (!allowed) {
      _cancelContact();
    } else {
      _contactSubscription ??= _watchContact(errandId).listen((result) {
        _contact = result;
        _show();
      });
    }
  }

  void _show() {
    final BaseState<ErrandView>? next = switch ((_errand, _offer)) {
      (AppError(:final messageError), _) ||
      (_, AppError(:final messageError)) => ErrorState(messageError),
      (Success(data: final errand), Success(data: final offer)) => SuccessState(
        ErrandView(
          errand: errand,
          offer: offer,
          contact: switch (_contact) {
            Success(:final data) => data,
            _ => null,
          },
          contactError: switch (_contact) {
            AppError(:final messageError) => messageError,
            _ => null,
          },
        ),
      ),
      _ => null,
    };
    if (next != null) emit(next);
  }

  void _cancelContact() {
    unawaited(_contactSubscription?.cancel());
    _contactSubscription = null;
    _contact = null;
  }

  void _cancel() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    _cancelContact();
  }

  @override
  Future<void> close() {
    _cancel();
    return super.close();
  }
}
