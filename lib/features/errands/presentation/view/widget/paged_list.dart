import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/core/theme/app_dimens.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:gebha_driver/core/widgets/inline_error.dart';
import 'package:gebha_driver/core/widgets/tab_status.dart';
import 'package:gebha_driver/features/errands/presentation/view/widget/errand_skeletons.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/live_pages_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// A live list with its skeleton, error, empty state and next pages. Only the
/// cards near the screen are built.
class PagedList<C extends LivePagesCubit<T>, T> extends StatelessWidget {
  const PagedList({
    super.key,
    required this.header,
    required this.empty,
    required this.itemBuilder,
  });

  final List<Widget> header;
  final Widget empty;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<C>();
    return BlocBuilder<C, BaseState<PagedItems<T>>?>(
      builder: (context, state) {
        final footer = switch (state) {
          null || LoadingState() => [const ErrandListSkeleton()],
          ErrorState(:final error) => [
            TabError(message: error, onRetry: cubit.load),
          ],
          SuccessState(:final data) => [
            if (data.items.isEmpty && !data.hasMore) empty,
            if (data.moreError case final error?)
              InlineError(message: error, onRetry: cubit.loadMore)
            else if (data.hasMore || data.isLoadingMore)
              CustomButton(
                title: context.l10n.showMore,
                kind: ButtonKind.secondary,
                isLoading: data.isLoadingMore,
                onTap: cubit.loadMore,
              ),
          ],
        };
        final items = switch (state) {
          SuccessState(:final data) => data.items,
          _ => <T>[],
        };
        return ListView.builder(
          padding: const EdgeInsets.all(
            AppSpacing.xl,
          ).add(EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
          itemCount: header.length + items.length + footer.length,
          itemBuilder: (context, index) {
            final item = index - header.length;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.card),
              child: item < 0
                  ? header[index]
                  : item < items.length
                  ? itemBuilder(context, items[item])
                  : footer[item - items.length],
            );
          },
        );
      },
    );
  }
}
