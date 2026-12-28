import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/errands/domain/entities/live_page.dart';

/// The pages of a live list, put together.
class PagedItems<T> {
  const PagedItems({
    required this.items,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.moreError,
  });

  final List<T> items;
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the last page did not come.
  final String? moreError;
}

class _Page<T> {
  _Page(this.after);

  DateTime? after;

  /// Kept while the page is read again, so nothing leaves the screen.
  LivePage<T>? data;
  String? error;
  bool isWaiting = true;
  StreamSubscription<void>? subscription;
}

/// Listens to a list one query at a time. Each page starts after the one before
/// it, and is read again when that end moves, so nothing falls between them.
/// The state is null until [load] is called.
abstract class LivePagesCubit<T> extends Cubit<BaseState<PagedItems<T>>?> {
  LivePagesCubit() : super(null);

  final List<_Page<T>> _pages = [];

  Stream<ResultApi<LivePage<T>>> watchPage(DateTime? after);

  Object idOf(T item);

  /// Starts listening, or starts again on a retry.
  void load() {
    _dropFrom(0);
    emit(const LoadingState());
    _open(null);
  }

  /// Reads the next page, or the last one again after it failed.
  void loadMore() {
    final last = _pages.lastOrNull;
    if (last == null || last.isWaiting) return;
    if (last.error != null) {
      _listen(last);
    } else if (last.data case LivePage<T>(isFull: true, :final lastAt)) {
      _open(lastAt);
    } else {
      return;
    }
    _show();
  }

  void _open(DateTime? after) {
    final page = _Page<T>(after);
    _pages.add(page);
    _listen(page);
  }

  void _listen(_Page<T> page) {
    unawaited(page.subscription?.cancel());
    page
      ..error = null
      ..isWaiting = true
      ..subscription = watchPage(page.after).listen((result) {
        page.isWaiting = false;
        switch (result) {
          case Success(:final data):
            page
              ..data = data
              ..error = null;
            _follow(page);
          case AppError(:final messageError):
            page.error = messageError;
        }
        _show();
      });
  }

  /// Moves the page after [page] to its new end.
  void _follow(_Page<T> page) {
    final next = _pages.indexOf(page) + 1;
    if (next == 0 || next == _pages.length) return;
    final data = page.data!;
    if (!data.isFull) {
      _dropFrom(next);
    } else if (_pages[next].after != data.lastAt) {
      _pages[next].after = data.lastAt;
      _listen(_pages[next]);
    }
  }

  void _show() {
    final first = _pages.first;
    if (first.error case final error?) {
      emit(ErrorState(error));
      return;
    }
    if (first.data == null) return;
    final ids = <Object>{};
    final last = _pages.last;
    emit(
      SuccessState(
        PagedItems(
          items: [
            for (final page in _pages)
              for (final item in page.data?.items ?? <T>[])
                if (ids.add(idOf(item))) item,
          ],
          hasMore: last.data?.isFull ?? false,
          isLoadingMore: last.data == null && last.isWaiting,
          moreError: last.error,
        ),
      ),
    );
  }

  void _dropFrom(int index) {
    for (final page in _pages.skip(index)) {
      unawaited(page.subscription?.cancel());
    }
    _pages.length = index.clamp(0, _pages.length);
  }

  @override
  Future<void> close() {
    _dropFrom(0);
    return super.close();
  }
}
