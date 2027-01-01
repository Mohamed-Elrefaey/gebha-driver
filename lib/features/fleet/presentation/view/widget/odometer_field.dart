import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/widgets/text_form_field_widget.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// The reading, typed as it is on the odometer.
class OdometerField extends StatefulWidget {
  const OdometerField({super.key, required this.km});

  /// When the page opens.
  final int? km;

  @override
  State<OdometerField> createState() => _OdometerFieldState();
}

class _OdometerFieldState extends State<OdometerField> {
  static const int _maxDigits = 7;

  late final _controller = TextEditingController(
    text: widget.km?.toString() ?? '',
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() => context.read<VehicleFormCubit>().setOdometer(
    int.tryParse(EgyptianPhone.toLatinDigits(_controller.text)),
  );

  @override
  Widget build(BuildContext context) => TextFormFieldWidget(
    controller: _controller,
    title: context.l10n.vehicleOdometerReading,
    hintText: context.l10n.vehicleOdometerHint,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp('[0-9\u0660-\u0669]')),
      LengthLimitingTextInputFormatter(_maxDigits),
    ],
    myValidator: (_) => null,
  );
}
