import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

extension OrderTypeUi on OrderType {
  String title(AppLocalizations l10n) => switch (this) {
    OrderType.buy => l10n.orderTypeBuy,
    OrderType.pickup => l10n.orderTypePickup,
    OrderType.send => l10n.orderTypeSend,
    OrderType.errand => l10n.orderTypeErrand,
  };

  AppIcons get icon => switch (this) {
    OrderType.buy => AppIcons.bag,
    OrderType.pickup => AppIcons.receipt,
    OrderType.send => AppIcons.box,
    OrderType.errand => AppIcons.tool,
  };

  /// The button that starts the work on an accepted order.
  String startLabel(AppLocalizations l10n) => switch (this) {
    OrderType.buy => l10n.startBuying,
    OrderType.pickup => l10n.startPickup,
    OrderType.send => l10n.startSend,
    OrderType.errand => l10n.startTask,
  };

  /// The button for when everything is with the driver.
  String leaveLabel(AppLocalizations l10n) => switch (this) {
    OrderType.buy => l10n.leaveAfterBuying,
    OrderType.pickup => l10n.leaveAfterPickup,
    OrderType.send => l10n.leaveAfterSend,
    OrderType.errand => l10n.goingToCustomer,
  };
}

extension OrderStatusUi on OrderStatus {
  String label(AppLocalizations l10n) => switch (this) {
    OrderStatus.accepted => l10n.statusAccepted,
    OrderStatus.preparing => l10n.statusPreparing,
    OrderStatus.onTheWay => l10n.statusOnTheWay,
    OrderStatus.delivered => l10n.statusDelivered,
    OrderStatus.cancelled => l10n.statusCancelled,
  };

  ChipTone get tone => switch (this) {
    OrderStatus.accepted || OrderStatus.preparing => ChipTone.brand,
    OrderStatus.onTheWay => ChipTone.warning,
    OrderStatus.delivered => ChipTone.success,
    OrderStatus.cancelled => ChipTone.danger,
  };
}
