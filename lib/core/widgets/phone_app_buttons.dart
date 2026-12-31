import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/utils/egyptian_phone.dart';
import 'package:gebha_driver/core/utils/geo_position.dart';
import 'package:gebha_driver/core/utils/phone_apps.dart';
import 'package:gebha_driver/core/widgets/app_banner.dart';
import 'package:gebha_driver/core/widgets/app_toast.dart';
import 'package:gebha_driver/core/widgets/custom_button.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the dialer with [phone], which is stored as `0020...`.
class CallButton extends StatelessWidget {
  const CallButton({super.key, required this.title, required this.phone});

  final String title;
  final String phone;

  @override
  Widget build(BuildContext context) => CustomButton(
    title: title,
    kind: ButtonKind.secondary,
    onTap: () => _open(
      context,
      serviceLocator<PhoneApps>().dial(EgyptianPhone.toE164(phone) ?? phone),
      context.l10n.dialerFailed,
    ),
  );
}

/// Opens the way to [place] in the maps app.
class DirectionsButton extends StatelessWidget {
  const DirectionsButton({
    super.key,
    required this.title,
    required this.place,
    this.kind = ButtonKind.primary,
  });

  final String title;
  final GeoPosition place;
  final ButtonKind kind;

  @override
  Widget build(BuildContext context) => CustomButton(
    title: title,
    kind: kind,
    onTap: () => _open(
      context,
      serviceLocator<PhoneApps>().showWay(place),
      context.l10n.mapsFailed,
    ),
  );
}

/// Opens the way through all of [stops], or to the first where the maps app
/// takes only one.
class RouteButton extends StatelessWidget {
  const RouteButton({super.key, required this.stops});

  final List<GeoPosition> stops;

  @override
  Widget build(BuildContext context) {
    final apps = serviceLocator<PhoneApps>();
    return CustomButton(
      title: apps.opensWholeRoute
          ? context.l10n.openWholeRoute
          : context.l10n.openNextStop,
      kind: ButtonKind.secondary,
      onTap: () =>
          _open(context, apps.showRoute(stops), context.l10n.mapsFailed),
    );
  }
}

Future<void> _open(
  BuildContext context,
  Future<bool> opening,
  String failure,
) async {
  if (await opening || !context.mounted) return;
  AppToast.show(context, failure, tone: BannerTone.danger);
}
