// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:cloud_functions/cloud_functions.dart' as _i809;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:firebase_messaging/firebase_messaging.dart' as _i892;
import 'package:firebase_storage/firebase_storage.dart' as _i457;
import 'package:gebha_driver/core/di/register_module.dart' as _i752;
import 'package:gebha_driver/core/networking/callable_client.dart' as _i87;
import 'package:gebha_driver/core/photos/photo_camera.dart' as _i105;
import 'package:gebha_driver/core/photos/photo_uploader.dart' as _i283;
import 'package:gebha_driver/core/routes/app_navigation.dart' as _i478;
import 'package:gebha_driver/core/session/session.dart' as _i215;
import 'package:gebha_driver/features/access/data/repo/application_data_source_imp.dart'
    as _i909;
import 'package:gebha_driver/features/access/data/repo/application_repo_imp.dart'
    as _i294;
import 'package:gebha_driver/features/access/domain/repo/application_data_source_interface.dart'
    as _i1073;
import 'package:gebha_driver/features/access/domain/repo/application_repo_interface.dart'
    as _i310;
import 'package:gebha_driver/features/access/domain/use_case/watch_application_use_case.dart'
    as _i100;
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart'
    as _i794;
import 'package:gebha_driver/features/access/presentation/view_model/application_cubit.dart'
    as _i14;
import 'package:gebha_driver/features/account/data/repo/account_data_source_imp.dart'
    as _i913;
import 'package:gebha_driver/features/account/data/repo/account_repo_imp.dart'
    as _i502;
import 'package:gebha_driver/features/account/domain/repo/account_data_source_interface.dart'
    as _i125;
import 'package:gebha_driver/features/account/domain/repo/account_repo_interface.dart'
    as _i971;
import 'package:gebha_driver/features/account/domain/use_case/watch_profile_use_case.dart'
    as _i123;
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart'
    as _i300;
import 'package:gebha_driver/features/app_section/view_model/app_section_cubit.dart'
    as _i640;
import 'package:gebha_driver/features/auth/data/repo/auth_data_source_imp.dart'
    as _i104;
import 'package:gebha_driver/features/auth/data/repo/auth_repo_imp.dart'
    as _i976;
import 'package:gebha_driver/features/auth/domain/repo/auth_data_source_interface.dart'
    as _i287;
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart'
    as _i265;
import 'package:gebha_driver/features/auth/domain/use_case/complete_profile_use_case.dart'
    as _i985;
import 'package:gebha_driver/features/auth/domain/use_case/resend_code_use_case.dart'
    as _i208;
import 'package:gebha_driver/features/auth/domain/use_case/reset_password_use_case.dart'
    as _i715;
import 'package:gebha_driver/features/auth/domain/use_case/send_reset_code_use_case.dart'
    as _i84;
import 'package:gebha_driver/features/auth/domain/use_case/sign_in_with_password_use_case.dart'
    as _i32;
import 'package:gebha_driver/features/auth/domain/use_case/sign_out_use_case.dart'
    as _i1048;
import 'package:gebha_driver/features/auth/domain/use_case/start_login_use_case.dart'
    as _i1021;
import 'package:gebha_driver/features/auth/domain/use_case/verify_code_use_case.dart'
    as _i96;
import 'package:gebha_driver/features/auth/presentation/view_model/complete_profile_cubit.dart'
    as _i446;
import 'package:gebha_driver/features/auth/presentation/view_model/login_cubit.dart'
    as _i806;
import 'package:gebha_driver/features/auth/presentation/view_model/password_cubit.dart'
    as _i410;
import 'package:gebha_driver/features/auth/presentation/view_model/reset_password_cubit.dart'
    as _i148;
import 'package:gebha_driver/features/auth/presentation/view_model/sign_out_cubit.dart'
    as _i699;
import 'package:gebha_driver/features/auth/presentation/view_model/verify_phone_cubit.dart'
    as _i711;
import 'package:gebha_driver/features/notifications/data/repo/notifications_data_source_imp.dart'
    as _i547;
import 'package:gebha_driver/features/notifications/data/repo/notifications_repo_imp.dart'
    as _i440;
import 'package:gebha_driver/features/notifications/data/repo/push_data_source_imp.dart'
    as _i914;
import 'package:gebha_driver/features/notifications/data/repo/push_repo_imp.dart'
    as _i948;
import 'package:gebha_driver/features/notifications/domain/repo/notifications_data_source_interface.dart'
    as _i37;
import 'package:gebha_driver/features/notifications/domain/repo/notifications_repo_interface.dart'
    as _i102;
import 'package:gebha_driver/features/notifications/domain/repo/push_data_source_interface.dart'
    as _i1072;
import 'package:gebha_driver/features/notifications/domain/repo/push_repo_interface.dart'
    as _i397;
import 'package:gebha_driver/features/notifications/domain/use_case/is_push_allowed_use_case.dart'
    as _i1008;
import 'package:gebha_driver/features/notifications/domain/use_case/mark_all_read_use_case.dart'
    as _i784;
import 'package:gebha_driver/features/notifications/domain/use_case/mark_notification_read_use_case.dart'
    as _i295;
import 'package:gebha_driver/features/notifications/domain/use_case/register_device_use_case.dart'
    as _i687;
import 'package:gebha_driver/features/notifications/domain/use_case/request_push_permission_once_use_case.dart'
    as _i633;
import 'package:gebha_driver/features/notifications/domain/use_case/request_push_permission_use_case.dart'
    as _i31;
import 'package:gebha_driver/features/notifications/domain/use_case/unregister_device_use_case.dart'
    as _i564;
import 'package:gebha_driver/features/notifications/domain/use_case/watch_notifications_use_case.dart'
    as _i597;
import 'package:gebha_driver/features/notifications/domain/use_case/watch_opened_push_use_case.dart'
    as _i336;
import 'package:gebha_driver/features/notifications/domain/use_case/watch_unread_count_use_case.dart'
    as _i893;
import 'package:gebha_driver/features/notifications/presentation/notification_opener.dart'
    as _i551;
import 'package:gebha_driver/features/notifications/presentation/view_model/notifications_cubit.dart'
    as _i810;
import 'package:gebha_driver/features/notifications/presentation/view_model/push_cubit.dart'
    as _i217;
import 'package:gebha_driver/features/notifications/presentation/view_model/push_permission_cubit.dart'
    as _i90;
import 'package:gebha_driver/features/notifications/presentation/view_model/unread_count_cubit.dart'
    as _i639;
import 'package:gebha_driver/features/orders/data/repo/orders_data_source_imp.dart'
    as _i97;
import 'package:gebha_driver/features/orders/data/repo/orders_repo_imp.dart'
    as _i574;
import 'package:gebha_driver/features/orders/domain/repo/orders_data_source_interface.dart'
    as _i946;
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart'
    as _i615;
import 'package:gebha_driver/features/orders/domain/use_case/accept_order_use_case.dart'
    as _i575;
import 'package:gebha_driver/features/orders/domain/use_case/advance_order_use_case.dart'
    as _i171;
import 'package:gebha_driver/features/orders/domain/use_case/confirm_delivery_use_case.dart'
    as _i128;
import 'package:gebha_driver/features/orders/domain/use_case/propose_item_change_use_case.dart'
    as _i429;
import 'package:gebha_driver/features/orders/domain/use_case/submit_bill_use_case.dart'
    as _i273;
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_order_use_case.dart'
    as _i593;
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_orders_use_case.dart'
    as _i346;
import 'package:gebha_driver/features/orders/domain/use_case/watch_my_orders_use_case.dart'
    as _i441;
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_items_use_case.dart'
    as _i508;
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_use_case.dart'
    as _i119;
import 'package:gebha_driver/features/orders/domain/use_case/withdraw_item_change_use_case.dart'
    as _i753;
import 'package:gebha_driver/features/orders/presentation/view_model/available_order_cubit.dart'
    as _i550;
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart'
    as _i462;
import 'package:gebha_driver/features/orders/presentation/view_model/order_cubit.dart'
    as _i807;
import 'package:gebha_driver/features/orders/presentation/view_model/orders_board_cubit.dart'
    as _i890;
import 'package:gebha_driver/features/tracking/data/repo/device_location_imp.dart'
    as _i353;
import 'package:gebha_driver/features/tracking/data/repo/tracking_data_source_imp.dart'
    as _i1067;
import 'package:gebha_driver/features/tracking/data/repo/tracking_repo_imp.dart'
    as _i520;
import 'package:gebha_driver/features/tracking/domain/repo/device_location_interface.dart'
    as _i659;
import 'package:gebha_driver/features/tracking/domain/repo/tracking_data_source_interface.dart'
    as _i975;
import 'package:gebha_driver/features/tracking/domain/repo/tracking_repo_interface.dart'
    as _i81;
import 'package:gebha_driver/features/tracking/domain/use_case/check_location_access_use_case.dart'
    as _i284;
import 'package:gebha_driver/features/tracking/domain/use_case/get_position_use_case.dart'
    as _i781;
import 'package:gebha_driver/features/tracking/domain/use_case/request_location_access_use_case.dart'
    as _i843;
import 'package:gebha_driver/features/tracking/domain/use_case/share_position_use_case.dart'
    as _i484;
import 'package:gebha_driver/features/tracking/domain/use_case/watch_position_use_case.dart'
    as _i822;
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart'
    as _i678;
import 'package:get_it/get_it.dart' as _i174;
import 'package:image_picker/image_picker.dart' as _i183;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.factory<_i640.AppSectionCubit>(() => _i640.AppSectionCubit());
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.auth);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.lazySingleton<_i809.FirebaseFunctions>(() => registerModule.functions);
    gh.lazySingleton<_i892.FirebaseMessaging>(() => registerModule.messaging);
    gh.lazySingleton<_i457.FirebaseStorage>(() => registerModule.storage);
    gh.lazySingleton<_i183.ImagePicker>(() => registerModule.imagePicker);
    gh.lazySingleton<_i478.AppNavigation>(() => _i478.AppNavigation());
    gh.lazySingleton<_i1073.ApplicationDataSource>(
      () => _i909.FirebaseApplicationDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i37.NotificationsDataSource>(
      () => _i547.FirebaseNotificationsDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i125.AccountDataSource>(
      () => _i913.FirebaseAccountDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i971.AccountRepo>(
      () => _i502.AccountRepoImpl(gh<_i125.AccountDataSource>()),
    );
    gh.lazySingleton<_i659.DeviceLocation>(
      () => const _i353.GeolocatorDeviceLocation(),
    );
    gh.factory<_i123.WatchProfileUseCase>(
      () => _i123.WatchProfileUseCase(gh<_i971.AccountRepo>()),
    );
    gh.lazySingleton<_i287.AuthDataSource>(
      () => _i104.FirebaseAuthDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.factory<_i300.AccountCubit>(
      () => _i300.AccountCubit(gh<_i123.WatchProfileUseCase>()),
    );
    gh.lazySingleton<_i310.ApplicationRepo>(
      () => _i294.ApplicationRepoImpl(gh<_i1073.ApplicationDataSource>()),
    );
    gh.factory<_i100.WatchApplicationUseCase>(
      () => _i100.WatchApplicationUseCase(gh<_i310.ApplicationRepo>()),
    );
    gh.lazySingleton<_i975.TrackingDataSource>(
      () => _i1067.FirestoreTrackingDataSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.lazySingleton<_i283.PhotoUploader>(
      () => _i283.FirebasePhotoUploader(gh<_i457.FirebaseStorage>()),
    );
    gh.lazySingleton<_i87.CallableClient>(
      () => _i87.CallableClient(gh<_i809.FirebaseFunctions>()),
    );
    gh.lazySingleton<_i105.PhotoCamera>(
      () => _i105.DevicePhotoCamera(gh<_i183.ImagePicker>()),
    );
    gh.lazySingleton<_i1072.PushDataSource>(
      () => _i914.FirebasePushDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i892.FirebaseMessaging>(),
      ),
    );
    gh.lazySingleton<_i215.Session>(
      () => _i215.FirebaseSession(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i102.NotificationsRepo>(
      () => _i440.NotificationsRepoImpl(gh<_i37.NotificationsDataSource>()),
    );
    gh.factory<_i784.MarkAllReadUseCase>(
      () => _i784.MarkAllReadUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.factory<_i295.MarkNotificationReadUseCase>(
      () => _i295.MarkNotificationReadUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.factory<_i597.WatchNotificationsUseCase>(
      () => _i597.WatchNotificationsUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.factory<_i893.WatchUnreadCountUseCase>(
      () => _i893.WatchUnreadCountUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.factory<_i639.UnreadCountCubit>(
      () => _i639.UnreadCountCubit(gh<_i893.WatchUnreadCountUseCase>()),
    );
    gh.lazySingleton<_i265.AuthRepo>(
      () => _i976.AuthRepoImpl(gh<_i287.AuthDataSource>()),
    );
    gh.lazySingleton<_i81.TrackingRepo>(
      () => _i520.TrackingRepoImpl(
        gh<_i659.DeviceLocation>(),
        gh<_i975.TrackingDataSource>(),
      ),
    );
    gh.lazySingleton<_i946.OrdersDataSource>(
      () => _i97.FirebaseOrdersDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
    );
    gh.factory<_i794.AccessCubit>(() => _i794.AccessCubit(gh<_i215.Session>()));
    gh.lazySingleton<_i397.PushRepo>(
      () => _i948.PushRepoImpl(gh<_i1072.PushDataSource>()),
    );
    gh.factory<_i985.CompleteProfileUseCase>(
      () => _i985.CompleteProfileUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i208.ResendCodeUseCase>(
      () => _i208.ResendCodeUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i715.ResetPasswordUseCase>(
      () => _i715.ResetPasswordUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i84.SendResetCodeUseCase>(
      () => _i84.SendResetCodeUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i32.SignInWithPasswordUseCase>(
      () => _i32.SignInWithPasswordUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i1021.StartLoginUseCase>(
      () => _i1021.StartLoginUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i96.VerifyCodeUseCase>(
      () => _i96.VerifyCodeUseCase(gh<_i265.AuthRepo>()),
    );
    gh.factory<_i711.VerifyPhoneCubit>(
      () => _i711.VerifyPhoneCubit(
        gh<_i96.VerifyCodeUseCase>(),
        gh<_i208.ResendCodeUseCase>(),
      ),
    );
    gh.factory<_i446.CompleteProfileCubit>(
      () => _i446.CompleteProfileCubit(gh<_i985.CompleteProfileUseCase>()),
    );
    gh.factory<_i1008.IsPushAllowedUseCase>(
      () => _i1008.IsPushAllowedUseCase(gh<_i397.PushRepo>()),
    );
    gh.factory<_i687.RegisterDeviceUseCase>(
      () => _i687.RegisterDeviceUseCase(gh<_i397.PushRepo>()),
    );
    gh.factory<_i633.RequestPushPermissionOnceUseCase>(
      () => _i633.RequestPushPermissionOnceUseCase(gh<_i397.PushRepo>()),
    );
    gh.factory<_i31.RequestPushPermissionUseCase>(
      () => _i31.RequestPushPermissionUseCase(gh<_i397.PushRepo>()),
    );
    gh.factory<_i564.UnregisterDeviceUseCase>(
      () => _i564.UnregisterDeviceUseCase(gh<_i397.PushRepo>()),
    );
    gh.factory<_i336.WatchOpenedPushUseCase>(
      () => _i336.WatchOpenedPushUseCase(gh<_i397.PushRepo>()),
    );
    gh.factory<_i14.ApplicationCubit>(
      () => _i14.ApplicationCubit(
        gh<_i100.WatchApplicationUseCase>(),
        gh<_i215.Session>(),
      ),
    );
    gh.factory<_i1048.SignOutUseCase>(
      () => _i1048.SignOutUseCase(
        gh<_i215.Session>(),
        gh<_i564.UnregisterDeviceUseCase>(),
        gh<_i687.RegisterDeviceUseCase>(),
      ),
    );
    gh.factory<_i810.NotificationsCubit>(
      () => _i810.NotificationsCubit(
        gh<_i597.WatchNotificationsUseCase>(),
        gh<_i295.MarkNotificationReadUseCase>(),
        gh<_i784.MarkAllReadUseCase>(),
      ),
    );
    gh.factory<_i551.NotificationOpener>(
      () => _i551.NotificationOpener(
        gh<_i215.Session>(),
        gh<_i478.AppNavigation>(),
      ),
    );
    gh.factory<_i284.CheckLocationAccessUseCase>(
      () => _i284.CheckLocationAccessUseCase(gh<_i81.TrackingRepo>()),
    );
    gh.factory<_i781.GetPositionUseCase>(
      () => _i781.GetPositionUseCase(gh<_i81.TrackingRepo>()),
    );
    gh.factory<_i843.RequestLocationAccessUseCase>(
      () => _i843.RequestLocationAccessUseCase(gh<_i81.TrackingRepo>()),
    );
    gh.factory<_i484.SharePositionUseCase>(
      () => _i484.SharePositionUseCase(gh<_i81.TrackingRepo>()),
    );
    gh.factory<_i822.WatchPositionUseCase>(
      () => _i822.WatchPositionUseCase(gh<_i81.TrackingRepo>()),
    );
    gh.lazySingleton<_i678.LocationCubit>(
      () => _i678.LocationCubit(
        gh<_i284.CheckLocationAccessUseCase>(),
        gh<_i843.RequestLocationAccessUseCase>(),
        gh<_i781.GetPositionUseCase>(),
        gh<_i822.WatchPositionUseCase>(),
        gh<_i484.SharePositionUseCase>(),
      ),
    );
    gh.lazySingleton<_i615.OrdersRepo>(
      () => _i574.OrdersRepoImpl(gh<_i946.OrdersDataSource>()),
    );
    gh.factory<_i148.ResetPasswordCubit>(
      () => _i148.ResetPasswordCubit(gh<_i715.ResetPasswordUseCase>()),
    );
    gh.factory<_i575.AcceptOrderUseCase>(
      () => _i575.AcceptOrderUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i171.AdvanceOrderUseCase>(
      () => _i171.AdvanceOrderUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i128.ConfirmDeliveryUseCase>(
      () => _i128.ConfirmDeliveryUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i429.ProposeItemChangeUseCase>(
      () => _i429.ProposeItemChangeUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i273.SubmitBillUseCase>(
      () => _i273.SubmitBillUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i593.WatchAvailableOrderUseCase>(
      () => _i593.WatchAvailableOrderUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i346.WatchAvailableOrdersUseCase>(
      () => _i346.WatchAvailableOrdersUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i441.WatchMyOrdersUseCase>(
      () => _i441.WatchMyOrdersUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i508.WatchOrderItemsUseCase>(
      () => _i508.WatchOrderItemsUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i119.WatchOrderUseCase>(
      () => _i119.WatchOrderUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i753.WithdrawItemChangeUseCase>(
      () => _i753.WithdrawItemChangeUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i806.LoginCubit>(
      () => _i806.LoginCubit(gh<_i1021.StartLoginUseCase>()),
    );
    gh.factory<_i890.OrdersBoardCubit>(
      () => _i890.OrdersBoardCubit(
        gh<_i346.WatchAvailableOrdersUseCase>(),
        gh<_i441.WatchMyOrdersUseCase>(),
      ),
    );
    gh.factory<_i410.PasswordCubit>(
      () => _i410.PasswordCubit(
        gh<_i32.SignInWithPasswordUseCase>(),
        gh<_i84.SendResetCodeUseCase>(),
      ),
    );
    gh.factory<_i90.PushPermissionCubit>(
      () => _i90.PushPermissionCubit(
        gh<_i1008.IsPushAllowedUseCase>(),
        gh<_i31.RequestPushPermissionUseCase>(),
      ),
    );
    gh.factory<_i699.SignOutCubit>(
      () => _i699.SignOutCubit(gh<_i1048.SignOutUseCase>()),
    );
    gh.factory<_i217.PushCubit>(
      () => _i217.PushCubit(
        gh<_i687.RegisterDeviceUseCase>(),
        gh<_i336.WatchOpenedPushUseCase>(),
        gh<_i295.MarkNotificationReadUseCase>(),
        gh<_i633.RequestPushPermissionOnceUseCase>(),
      ),
    );
    gh.factory<_i807.OrderCubit>(
      () => _i807.OrderCubit(
        gh<_i119.WatchOrderUseCase>(),
        gh<_i508.WatchOrderItemsUseCase>(),
      ),
    );
    gh.factory<_i462.OrderActionCubit>(
      () => _i462.OrderActionCubit(
        gh<_i575.AcceptOrderUseCase>(),
        gh<_i171.AdvanceOrderUseCase>(),
        gh<_i273.SubmitBillUseCase>(),
        gh<_i429.ProposeItemChangeUseCase>(),
        gh<_i753.WithdrawItemChangeUseCase>(),
        gh<_i128.ConfirmDeliveryUseCase>(),
      ),
    );
    gh.factory<_i550.AvailableOrderCubit>(
      () => _i550.AvailableOrderCubit(gh<_i593.WatchAvailableOrderUseCase>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i752.RegisterModule {}
