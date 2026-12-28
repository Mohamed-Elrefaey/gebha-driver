import 'package:gebha_driver/core/widgets/app_icon.dart';
import 'package:gebha_driver/core/widgets/status_chip.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';

extension OrderTypeUi on OrderType {
  String get title => switch (this) {
    OrderType.buy => 'شراء حاجات',
    OrderType.pickup => 'استلام أوردر',
    OrderType.send => 'توصيل حاجة',
    OrderType.errand => 'إيرند',
  };

  AppIcons get icon => switch (this) {
    OrderType.buy => AppIcons.bag,
    OrderType.pickup => AppIcons.receipt,
    OrderType.send => AppIcons.box,
    OrderType.errand => AppIcons.tool,
  };

  /// The button that starts the work on an accepted order.
  String get startLabel => switch (this) {
    OrderType.buy => 'ابدأ الشراء',
    OrderType.pickup => 'رايح أستلم الأوردر',
    OrderType.send => 'رايح أستلم الحاجة',
    OrderType.errand => 'ابدأ المهمة',
  };

  /// The button for when everything is with the driver.
  String get leaveLabel => switch (this) {
    OrderType.buy => 'اشتريت كله، رايح للعميل',
    OrderType.pickup => 'استلمت الأوردر، رايح للعميل',
    OrderType.send => 'استلمت الحاجة، رايح للمستلم',
    OrderType.errand => 'رايح للعميل',
  };
}

extension OrderStatusUi on OrderStatus {
  String get label => switch (this) {
    OrderStatus.accepted => 'قبلته',
    OrderStatus.preparing => 'بيتجهّز',
    OrderStatus.onTheWay => 'في الطريق',
    OrderStatus.delivered => 'اتسلّم',
    OrderStatus.cancelled => 'اتلغى',
  };

  ChipTone get tone => switch (this) {
    OrderStatus.accepted || OrderStatus.preparing => ChipTone.brand,
    OrderStatus.onTheWay => ChipTone.warning,
    OrderStatus.delivered => ChipTone.success,
    OrderStatus.cancelled => ChipTone.danger,
  };
}
