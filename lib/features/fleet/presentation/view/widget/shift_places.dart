import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/state/base_state.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_sending.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_places_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Tells [ShiftPlacesCubit] what the shift and the app are doing.
class ShiftPlaces extends StatefulWidget {
  const ShiftPlaces({super.key, required this.child});

  final Widget child;

  @override
  State<ShiftPlaces> createState() => _ShiftPlacesState();
}

class _ShiftPlacesState extends State<ShiftPlaces> {
  late final ShiftPlacesCubit _places;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _places = context.read<ShiftPlacesCubit>();
    _lifecycle = AppLifecycleListener(
      onPause: () => _places.setOpen(false),
      onRestart: () => _places.setOpen(true),
    );
    _follow(context.read<ShiftCubit>().state);
  }

  void _follow(BaseState<Shift>? state) {
    if (state case SuccessState(:final data)) _places.follow(data.status);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ShiftCubit, BaseState<Shift>?>(
        listener: (context, state) => _follow(state),
      ),
      // The photos of the return are on their way, and the confirmation with
      // them.
      BlocListener<ShiftWorkCubit, BaseState<ShiftSending>?>(
        listener: (context, state) {
          if (state case SuccessState(
            data: ShiftSending(work: ShiftWork(stage: ShiftStage.handIn)),
          )) {
            _places.flush();
          }
        },
      ),
    ],
    child: widget.child,
  );
}
