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
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart'
    as _i794;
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
import 'package:gebha_driver/features/signup/data/repo/signup_data_source_imp.dart'
    as _i403;
import 'package:gebha_driver/features/signup/data/repo/signup_photo_data_source_imp.dart'
    as _i855;
import 'package:gebha_driver/features/signup/data/repo/signup_repo_imp.dart'
    as _i331;
import 'package:gebha_driver/features/signup/domain/repo/signup_data_source_interface.dart'
    as _i270;
import 'package:gebha_driver/features/signup/domain/repo/signup_photo_data_source_interface.dart'
    as _i963;
import 'package:gebha_driver/features/signup/domain/repo/signup_repo_interface.dart'
    as _i495;
import 'package:gebha_driver/features/signup/domain/use_case/save_name_use_case.dart'
    as _i877;
import 'package:gebha_driver/features/signup/domain/use_case/save_plate_number_use_case.dart'
    as _i900;
import 'package:gebha_driver/features/signup/domain/use_case/save_step_use_case.dart'
    as _i113;
import 'package:gebha_driver/features/signup/domain/use_case/save_vehicle_use_case.dart'
    as _i926;
import 'package:gebha_driver/features/signup/domain/use_case/submit_application_use_case.dart'
    as _i657;
import 'package:gebha_driver/features/signup/domain/use_case/take_lost_photo_use_case.dart'
    as _i1000;
import 'package:gebha_driver/features/signup/domain/use_case/take_photo_use_case.dart'
    as _i55;
import 'package:gebha_driver/features/signup/domain/use_case/upload_photo_use_case.dart'
    as _i106;
import 'package:gebha_driver/features/signup/domain/use_case/watch_application_use_case.dart'
    as _i738;
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart'
    as _i249;
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart'
    as _i289;
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart'
    as _i195;
import 'package:gebha_driver/features/signup/presentation/view_model/submit_application_cubit.dart'
    as _i696;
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
    gh.lazySingleton<_i215.Session>(
      () => _i215.FirebaseSession(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i963.SignupPhotoDataSource>(
      () => _i855.DeviceSignupPhotoDataSource(
        gh<_i105.PhotoCamera>(),
        gh<_i283.PhotoUploader>(),
      ),
    );
    gh.lazySingleton<_i270.SignupDataSource>(
      () => _i403.FirebaseSignupDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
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
    gh.factory<_i1048.SignOutUseCase>(
      () => _i1048.SignOutUseCase(gh<_i215.Session>()),
    );
    gh.factory<_i699.SignOutCubit>(
      () => _i699.SignOutCubit(gh<_i1048.SignOutUseCase>()),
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
    gh.lazySingleton<_i495.SignupRepo>(
      () => _i331.SignupRepoImpl(
        gh<_i270.SignupDataSource>(),
        gh<_i963.SignupPhotoDataSource>(),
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
    gh.factory<_i807.OrderCubit>(
      () => _i807.OrderCubit(
        gh<_i119.WatchOrderUseCase>(),
        gh<_i508.WatchOrderItemsUseCase>(),
      ),
    );
    gh.factory<_i877.SaveNameUseCase>(
      () => _i877.SaveNameUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i900.SavePlateNumberUseCase>(
      () => _i900.SavePlateNumberUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i113.SaveStepUseCase>(
      () => _i113.SaveStepUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i926.SaveVehicleUseCase>(
      () => _i926.SaveVehicleUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i657.SubmitApplicationUseCase>(
      () => _i657.SubmitApplicationUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i1000.TakeLostPhotoUseCase>(
      () => _i1000.TakeLostPhotoUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i55.TakePhotoUseCase>(
      () => _i55.TakePhotoUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i106.UploadPhotoUseCase>(
      () => _i106.UploadPhotoUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i738.WatchApplicationUseCase>(
      () => _i738.WatchApplicationUseCase(gh<_i495.SignupRepo>()),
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
    gh.factory<_i249.SaveDraftCubit>(
      () => _i249.SaveDraftCubit(
        gh<_i877.SaveNameUseCase>(),
        gh<_i926.SaveVehicleUseCase>(),
        gh<_i900.SavePlateNumberUseCase>(),
      ),
    );
    gh.factory<_i195.SignupPhotosCubit>(
      () => _i195.SignupPhotosCubit(
        gh<_i55.TakePhotoUseCase>(),
        gh<_i1000.TakeLostPhotoUseCase>(),
        gh<_i106.UploadPhotoUseCase>(),
      ),
    );
    gh.factory<_i696.SubmitApplicationCubit>(
      () => _i696.SubmitApplicationCubit(gh<_i657.SubmitApplicationUseCase>()),
    );
    gh.factory<_i289.SignupCubit>(
      () => _i289.SignupCubit(
        gh<_i738.WatchApplicationUseCase>(),
        gh<_i113.SaveStepUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i752.RegisterModule {}
