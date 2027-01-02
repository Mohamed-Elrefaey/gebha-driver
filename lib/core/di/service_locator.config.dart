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
import 'package:gebha_driver/core/networking/trial_config.dart' as _i911;
import 'package:gebha_driver/core/photos/photo_camera.dart' as _i105;
import 'package:gebha_driver/core/photos/photo_uploader.dart' as _i283;
import 'package:gebha_driver/core/photos/trial_photos.dart' as _i1063;
import 'package:gebha_driver/core/routes/app_navigation.dart' as _i478;
import 'package:gebha_driver/core/session/fleet_session.dart' as _i944;
import 'package:gebha_driver/core/session/session.dart' as _i215;
import 'package:gebha_driver/core/utils/phone_apps.dart' as _i509;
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
import 'package:gebha_driver/features/account/domain/use_case/remove_profile_photo_use_case.dart'
    as _i634;
import 'package:gebha_driver/features/account/domain/use_case/set_new_orders_use_case.dart'
    as _i571;
import 'package:gebha_driver/features/account/domain/use_case/set_profile_photo_use_case.dart'
    as _i566;
import 'package:gebha_driver/features/account/domain/use_case/take_profile_photo_use_case.dart'
    as _i147;
import 'package:gebha_driver/features/account/domain/use_case/watch_profile_use_case.dart'
    as _i123;
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart'
    as _i300;
import 'package:gebha_driver/features/account/presentation/view_model/profile_photo_cubit.dart'
    as _i808;
import 'package:gebha_driver/features/app_section/view_model/app_section_cubit.dart'
    as _i640;
import 'package:gebha_driver/features/app_update/data/repo/app_update_data_source_imp.dart'
    as _i397;
import 'package:gebha_driver/features/app_update/data/repo/app_update_repo_imp.dart'
    as _i937;
import 'package:gebha_driver/features/app_update/domain/repo/app_update_data_source_interface.dart'
    as _i53;
import 'package:gebha_driver/features/app_update/domain/repo/app_update_repo_interface.dart'
    as _i480;
import 'package:gebha_driver/features/app_update/domain/use_case/check_app_update_use_case.dart'
    as _i10;
import 'package:gebha_driver/features/app_update/domain/use_case/download_app_update_use_case.dart'
    as _i389;
import 'package:gebha_driver/features/app_update/presentation/view_model/app_update_cubit.dart'
    as _i760;
import 'package:gebha_driver/features/auth/data/repo/auth_data_source_imp.dart'
    as _i104;
import 'package:gebha_driver/features/auth/data/repo/auth_repo_imp.dart'
    as _i976;
import 'package:gebha_driver/features/auth/domain/repo/auth_data_source_interface.dart'
    as _i287;
import 'package:gebha_driver/features/auth/domain/repo/auth_repo_interface.dart'
    as _i266;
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
    as _i807;
import 'package:gebha_driver/features/auth/presentation/view_model/password_cubit.dart'
    as _i410;
import 'package:gebha_driver/features/auth/presentation/view_model/reset_password_cubit.dart'
    as _i149;
import 'package:gebha_driver/features/auth/presentation/view_model/sign_out_cubit.dart'
    as _i700;
import 'package:gebha_driver/features/auth/presentation/view_model/verify_phone_cubit.dart'
    as _i711;
import 'package:gebha_driver/features/chat/data/repo/chat_data_source_imp.dart'
    as _i70;
import 'package:gebha_driver/features/chat/data/repo/chat_outbox_imp.dart'
    as _i797;
import 'package:gebha_driver/features/chat/data/repo/chat_repo_imp.dart'
    as _i996;
import 'package:gebha_driver/features/chat/domain/repo/chat_data_source_interface.dart'
    as _i22;
import 'package:gebha_driver/features/chat/domain/repo/chat_outbox_interface.dart'
    as _i685;
import 'package:gebha_driver/features/chat/domain/repo/chat_repo_interface.dart'
    as _i871;
import 'package:gebha_driver/features/chat/domain/use_case/forget_unsent_messages_use_case.dart'
    as _i898;
import 'package:gebha_driver/features/chat/domain/use_case/get_unsent_messages_use_case.dart'
    as _i339;
import 'package:gebha_driver/features/chat/domain/use_case/mark_messages_read_use_case.dart'
    as _i153;
import 'package:gebha_driver/features/chat/domain/use_case/send_message_use_case.dart'
    as _i518;
import 'package:gebha_driver/features/chat/domain/use_case/watch_messages_use_case.dart'
    as _i74;
import 'package:gebha_driver/features/chat/presentation/view_model/chat_cubit.dart'
    as _i586;
import 'package:gebha_driver/features/errands/data/repo/errands_data_source_imp.dart'
    as _i673;
import 'package:gebha_driver/features/errands/data/repo/errands_repo_imp.dart'
    as _i802;
import 'package:gebha_driver/features/errands/domain/repo/errands_data_source_interface.dart'
    as _i290;
import 'package:gebha_driver/features/errands/domain/repo/errands_repo_interface.dart'
    as _i455;
import 'package:gebha_driver/features/errands/domain/use_case/finish_errand_use_case.dart'
    as _i442;
import 'package:gebha_driver/features/errands/domain/use_case/make_offer_use_case.dart'
    as _i124;
import 'package:gebha_driver/features/errands/domain/use_case/read_server_clock_use_case.dart'
    as _i1004;
import 'package:gebha_driver/features/errands/domain/use_case/start_errand_use_case.dart'
    as _i806;
import 'package:gebha_driver/features/errands/domain/use_case/take_lost_photo_use_case.dart'
    as _i827;
import 'package:gebha_driver/features/errands/domain/use_case/take_proof_photo_use_case.dart'
    as _i486;
import 'package:gebha_driver/features/errands/domain/use_case/upload_proof_use_case.dart'
    as _i864;
import 'package:gebha_driver/features/errands/domain/use_case/watch_errand_contact_use_case.dart'
    as _i280;
import 'package:gebha_driver/features/errands/domain/use_case/watch_errand_use_case.dart'
    as _i6;
import 'package:gebha_driver/features/errands/domain/use_case/watch_my_offer_use_case.dart'
    as _i366;
import 'package:gebha_driver/features/errands/domain/use_case/watch_my_offers_use_case.dart'
    as _i329;
import 'package:gebha_driver/features/errands/domain/use_case/watch_open_errands_use_case.dart'
    as _i56;
import 'package:gebha_driver/features/errands/domain/use_case/withdraw_offer_use_case.dart'
    as _i931;
import 'package:gebha_driver/features/errands/presentation/view_model/errand_action_cubit.dart'
    as _i688;
import 'package:gebha_driver/features/errands/presentation/view_model/errand_cubit.dart'
    as _i1003;
import 'package:gebha_driver/features/errands/presentation/view_model/errands_cubit.dart'
    as _i891;
import 'package:gebha_driver/features/errands/presentation/view_model/my_offers_cubit.dart'
    as _i212;
import 'package:gebha_driver/features/errands/presentation/view_model/offer_errand_cubit.dart'
    as _i997;
import 'package:gebha_driver/features/errands/presentation/view_model/proof_cubit.dart'
    as _i504;
import 'package:gebha_driver/features/errands/presentation/view_model/server_clock_cubit.dart'
    as _i387;
import 'package:gebha_driver/features/fleet/data/repo/expense_camera_imp.dart'
    as _i756;
import 'package:gebha_driver/features/fleet/data/repo/fleet_workday_data_source_imp.dart'
    as _i268;
import 'package:gebha_driver/features/fleet/data/repo/fleet_workday_repo_imp.dart'
    as _i19;
import 'package:gebha_driver/features/fleet/data/repo/place_data_source_imp.dart'
    as _i234;
import 'package:gebha_driver/features/fleet/data/repo/place_repo_imp.dart'
    as _i707;
import 'package:gebha_driver/features/fleet/data/repo/place_store_imp.dart'
    as _i148;
import 'package:gebha_driver/features/fleet/data/repo/shift_code_data_source_imp.dart'
    as _i984;
import 'package:gebha_driver/features/fleet/data/repo/shift_code_repo_imp.dart'
    as _i867;
import 'package:gebha_driver/features/fleet/data/repo/shift_data_source_imp.dart'
    as _i297;
import 'package:gebha_driver/features/fleet/data/repo/shift_outbox_imp.dart'
    as _i826;
import 'package:gebha_driver/features/fleet/data/repo/shift_repo_imp.dart'
    as _i745;
import 'package:gebha_driver/features/fleet/data/repo/shift_task_data_source_imp.dart'
    as _i267;
import 'package:gebha_driver/features/fleet/data/repo/shift_task_outbox_imp.dart'
    as _i461;
import 'package:gebha_driver/features/fleet/data/repo/shift_task_repo_imp.dart'
    as _i932;
import 'package:gebha_driver/features/fleet/data/repo/shift_work_data_source_imp.dart'
    as _i68;
import 'package:gebha_driver/features/fleet/data/repo/shift_work_repo_imp.dart'
    as _i699;
import 'package:gebha_driver/features/fleet/data/repo/vehicle_form_repo_imp.dart'
    as _i912;
import 'package:gebha_driver/features/fleet/data/repo/vehicle_photo_data_source_imp.dart'
    as _i312;
import 'package:gebha_driver/features/fleet/domain/repo/expense_camera_interface.dart'
    as _i328;
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_data_source_interface.dart'
    as _i440;
import 'package:gebha_driver/features/fleet/domain/repo/fleet_workday_repo_interface.dart'
    as _i438;
import 'package:gebha_driver/features/fleet/domain/repo/place_data_source_interface.dart'
    as _i1033;
import 'package:gebha_driver/features/fleet/domain/repo/place_repo_interface.dart'
    as _i790;
import 'package:gebha_driver/features/fleet/domain/repo/place_store_interface.dart'
    as _i583;
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_data_source_interface.dart'
    as _i262;
import 'package:gebha_driver/features/fleet/domain/repo/shift_code_repo_interface.dart'
    as _i88;
import 'package:gebha_driver/features/fleet/domain/repo/shift_data_source_interface.dart'
    as _i281;
import 'package:gebha_driver/features/fleet/domain/repo/shift_outbox_interface.dart'
    as _i465;
import 'package:gebha_driver/features/fleet/domain/repo/shift_repo_interface.dart'
    as _i992;
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_data_source_interface.dart'
    as _i154;
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_outbox_interface.dart'
    as _i928;
import 'package:gebha_driver/features/fleet/domain/repo/shift_task_repo_interface.dart'
    as _i18;
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_data_source_interface.dart'
    as _i477;
import 'package:gebha_driver/features/fleet/domain/repo/shift_work_repo_interface.dart'
    as _i295;
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_form_repo_interface.dart'
    as _i243;
import 'package:gebha_driver/features/fleet/domain/repo/vehicle_photo_data_source_interface.dart'
    as _i532;
import 'package:gebha_driver/features/fleet/domain/use_case/add_shift_task_use_case.dart'
    as _i155;
import 'package:gebha_driver/features/fleet/domain/use_case/add_shift_work_use_case.dart'
    as _i585;
import 'package:gebha_driver/features/fleet/domain/use_case/cancel_return_use_case.dart'
    as _i368;
import 'package:gebha_driver/features/fleet/domain/use_case/confirm_settlement_use_case.dart'
    as _i89;
import 'package:gebha_driver/features/fleet/domain/use_case/confirm_task_reading_use_case.dart'
    as _i839;
import 'package:gebha_driver/features/fleet/domain/use_case/forget_shift_work_use_case.dart'
    as _i485;
import 'package:gebha_driver/features/fleet/domain/use_case/get_my_scores_use_case.dart'
    as _i844;
import 'package:gebha_driver/features/fleet/domain/use_case/get_shift_money_use_case.dart'
    as _i468;
import 'package:gebha_driver/features/fleet/domain/use_case/get_shift_tasks_use_case.dart'
    as _i930;
import 'package:gebha_driver/features/fleet/domain/use_case/get_waiting_shift_work_use_case.dart'
    as _i90;
import 'package:gebha_driver/features/fleet/domain/use_case/open_expense_draft_use_case.dart'
    as _i142;
import 'package:gebha_driver/features/fleet/domain/use_case/open_vehicle_form_use_case.dart'
    as _i1018;
import 'package:gebha_driver/features/fleet/domain/use_case/record_place_use_case.dart'
    as _i168;
import 'package:gebha_driver/features/fleet/domain/use_case/refuse_fleet_order_use_case.dart'
    as _i686;
import 'package:gebha_driver/features/fleet/domain/use_case/remove_shift_task_use_case.dart'
    as _i925;
import 'package:gebha_driver/features/fleet/domain/use_case/report_place_use_case.dart'
    as _i360;
import 'package:gebha_driver/features/fleet/domain/use_case/save_expense_draft_use_case.dart'
    as _i299;
import 'package:gebha_driver/features/fleet/domain/use_case/save_vehicle_form_use_case.dart'
    as _i539;
import 'package:gebha_driver/features/fleet/domain/use_case/send_shift_tasks_use_case.dart'
    as _i257;
import 'package:gebha_driver/features/fleet/domain/use_case/send_shift_work_use_case.dart'
    as _i467;
import 'package:gebha_driver/features/fleet/domain/use_case/send_track_use_case.dart'
    as _i91;
import 'package:gebha_driver/features/fleet/domain/use_case/sign_in_with_shift_code_use_case.dart'
    as _i265;
import 'package:gebha_driver/features/fleet/domain/use_case/start_return_use_case.dart'
    as _i129;
import 'package:gebha_driver/features/fleet/domain/use_case/sync_places_use_case.dart'
    as _i919;
import 'package:gebha_driver/features/fleet/domain/use_case/take_expense_photo_use_case.dart'
    as _i524;
import 'package:gebha_driver/features/fleet/domain/use_case/take_lost_expense_photo_use_case.dart'
    as _i1040;
import 'package:gebha_driver/features/fleet/domain/use_case/take_lost_vehicle_photo_use_case.dart'
    as _i642;
import 'package:gebha_driver/features/fleet/domain/use_case/take_vehicle_photo_use_case.dart'
    as _i298;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_driver_use_case.dart'
    as _i219;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_enabled_use_case.dart'
    as _i1059;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_fleet_orders_use_case.dart'
    as _i977;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_session_ends_use_case.dart'
    as _i311;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_records_use_case.dart'
    as _i1046;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_use_case.dart'
    as _i576;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_shift_work_use_case.dart'
    as _i1066;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_statements_use_case.dart'
    as _i383;
import 'package:gebha_driver/features/fleet/domain/use_case/watch_task_changes_use_case.dart'
    as _i340;
import 'package:gebha_driver/features/fleet/presentation/view_model/add_shift_task_cubit.dart'
    as _i175;
import 'package:gebha_driver/features/fleet/presentation/view_model/confirm_settlement_cubit.dart'
    as _i475;
import 'package:gebha_driver/features/fleet/presentation/view_model/expense_form_cubit.dart'
    as _i557;
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_driver_cubit.dart'
    as _i522;
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_enabled_cubit.dart'
    as _i358;
import 'package:gebha_driver/features/fleet/presentation/view_model/refuse_order_cubit.dart'
    as _i965;
import 'package:gebha_driver/features/fleet/presentation/view_model/scores_cubit.dart'
    as _i375;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_code_cubit.dart'
    as _i187;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart'
    as _i643;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_money_cubit.dart'
    as _i917;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_orders_cubit.dart'
    as _i895;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_places_cubit.dart'
    as _i993;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_records_cubit.dart'
    as _i929;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_tasks_cubit.dart'
    as _i553;
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart'
    as _i404;
import 'package:gebha_driver/features/fleet/presentation/view_model/statements_cubit.dart'
    as _i621;
import 'package:gebha_driver/features/fleet/presentation/view_model/submit_vehicle_form_cubit.dart'
    as _i160;
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart'
    as _i722;
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_return_cubit.dart'
    as _i894;
import 'package:gebha_driver/features/notifications/data/repo/notifications_data_source_imp.dart'
    as _i547;
import 'package:gebha_driver/features/notifications/data/repo/notifications_repo_imp.dart'
    as _i441;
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
    as _i398;
import 'package:gebha_driver/features/notifications/domain/use_case/is_push_allowed_use_case.dart'
    as _i1008;
import 'package:gebha_driver/features/notifications/domain/use_case/mark_all_read_use_case.dart'
    as _i784;
import 'package:gebha_driver/features/notifications/domain/use_case/mark_notification_read_use_case.dart'
    as _i296;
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
import 'package:gebha_driver/features/notifications/domain/use_case/watch_received_push_use_case.dart'
    as _i1022;
import 'package:gebha_driver/features/notifications/domain/use_case/watch_unread_count_use_case.dart'
    as _i893;
import 'package:gebha_driver/features/notifications/presentation/notification_opener.dart'
    as _i551;
import 'package:gebha_driver/features/notifications/presentation/view_model/notifications_cubit.dart'
    as _i810;
import 'package:gebha_driver/features/notifications/presentation/view_model/push_cubit.dart'
    as _i217;
import 'package:gebha_driver/features/notifications/presentation/view_model/push_permission_cubit.dart'
    as _i92;
import 'package:gebha_driver/features/notifications/presentation/view_model/received_push_cubit.dart'
    as _i565;
import 'package:gebha_driver/features/notifications/presentation/view_model/unread_count_cubit.dart'
    as _i639;
import 'package:gebha_driver/features/orders/data/repo/order_photos_repo_imp.dart'
    as _i946;
import 'package:gebha_driver/features/orders/data/repo/orders_data_source_imp.dart'
    as _i97;
import 'package:gebha_driver/features/orders/data/repo/orders_repo_imp.dart'
    as _i574;
import 'package:gebha_driver/features/orders/data/repo/visited_stops_imp.dart'
    as _i847;
import 'package:gebha_driver/features/orders/domain/repo/order_photos_data_source_interface.dart'
    as _i584;
import 'package:gebha_driver/features/orders/domain/repo/order_photos_repo_interface.dart'
    as _i942;
import 'package:gebha_driver/features/orders/domain/repo/orders_data_source_interface.dart'
    as _i947;
import 'package:gebha_driver/features/orders/domain/repo/orders_repo_interface.dart'
    as _i615;
import 'package:gebha_driver/features/orders/domain/repo/visited_stops_interface.dart'
    as _i811;
import 'package:gebha_driver/features/orders/domain/use_case/accept_order_use_case.dart'
    as _i575;
import 'package:gebha_driver/features/orders/domain/use_case/add_delivery_proof_use_case.dart'
    as _i690;
import 'package:gebha_driver/features/orders/domain/use_case/advance_order_use_case.dart'
    as _i171;
import 'package:gebha_driver/features/orders/domain/use_case/confirm_delivery_use_case.dart'
    as _i128;
import 'package:gebha_driver/features/orders/domain/use_case/get_order_photo_use_case.dart'
    as _i1055;
import 'package:gebha_driver/features/orders/domain/use_case/get_visited_stops_use_case.dart'
    as _i151;
import 'package:gebha_driver/features/orders/domain/use_case/propose_item_change_use_case.dart'
    as _i429;
import 'package:gebha_driver/features/orders/domain/use_case/report_locked_code_use_case.dart'
    as _i61;
import 'package:gebha_driver/features/orders/domain/use_case/save_visited_stops_use_case.dart'
    as _i67;
import 'package:gebha_driver/features/orders/domain/use_case/submit_bill_use_case.dart'
    as _i273;
import 'package:gebha_driver/features/orders/domain/use_case/take_lost_photo_use_case.dart'
    as _i665;
import 'package:gebha_driver/features/orders/domain/use_case/take_photo_use_case.dart'
    as _i479;
import 'package:gebha_driver/features/orders/domain/use_case/upload_order_photo_use_case.dart'
    as _i21;
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_order_use_case.dart'
    as _i593;
import 'package:gebha_driver/features/orders/domain/use_case/watch_available_orders_use_case.dart'
    as _i346;
import 'package:gebha_driver/features/orders/domain/use_case/watch_my_orders_use_case.dart'
    as _i443;
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_items_use_case.dart'
    as _i508;
import 'package:gebha_driver/features/orders/domain/use_case/watch_order_use_case.dart'
    as _i119;
import 'package:gebha_driver/features/orders/domain/use_case/withdraw_item_change_use_case.dart'
    as _i753;
import 'package:gebha_driver/features/orders/presentation/view/map/route_map.dart'
    as _i17;
import 'package:gebha_driver/features/orders/presentation/view/map/tile_route_map.dart'
    as _i439;
import 'package:gebha_driver/features/orders/presentation/view_model/available_order_cubit.dart'
    as _i550;
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart'
    as _i462;
import 'package:gebha_driver/features/orders/presentation/view_model/order_cubit.dart'
    as _i812;
import 'package:gebha_driver/features/orders/presentation/view_model/order_photo_cubit.dart'
    as _i78;
import 'package:gebha_driver/features/orders/presentation/view_model/orders_board_cubit.dart'
    as _i890;
import 'package:gebha_driver/features/orders/presentation/view_model/route_cubit.dart'
    as _i60;
import 'package:gebha_driver/features/orders/presentation/view_model/saved_photo_cubit.dart'
    as _i792;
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
    as _i107;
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
import 'package:gebha_driver/features/support/data/repo/support_data_source_imp.dart'
    as _i426;
import 'package:gebha_driver/features/support/data/repo/support_repo_imp.dart'
    as _i1056;
import 'package:gebha_driver/features/support/domain/repo/support_data_source_interface.dart'
    as _i452;
import 'package:gebha_driver/features/support/domain/repo/support_repo_interface.dart'
    as _i704;
import 'package:gebha_driver/features/support/domain/use_case/forget_unsent_support_use_case.dart'
    as _i337;
import 'package:gebha_driver/features/support/domain/use_case/get_unsent_support_use_case.dart'
    as _i908;
import 'package:gebha_driver/features/support/domain/use_case/mark_support_read_use_case.dart'
    as _i902;
import 'package:gebha_driver/features/support/domain/use_case/send_support_message_use_case.dart'
    as _i559;
import 'package:gebha_driver/features/support/domain/use_case/watch_support_chat_use_case.dart'
    as _i726;
import 'package:gebha_driver/features/support/domain/use_case/watch_support_messages_use_case.dart'
    as _i412;
import 'package:gebha_driver/features/support/presentation/view_model/support_chat_cubit.dart'
    as _i338;
import 'package:gebha_driver/features/tracking/data/repo/device_location_imp.dart'
    as _i353;
import 'package:gebha_driver/features/tracking/data/repo/presence_data_source_imp.dart'
    as _i543;
import 'package:gebha_driver/features/tracking/data/repo/tracking_data_source_imp.dart'
    as _i1067;
import 'package:gebha_driver/features/tracking/data/repo/tracking_repo_imp.dart'
    as _i520;
import 'package:gebha_driver/features/tracking/domain/repo/device_location_interface.dart'
    as _i659;
import 'package:gebha_driver/features/tracking/domain/repo/presence_data_source_interface.dart'
    as _i910;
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
import 'package:gebha_driver/features/tracking/presentation/presence_reporter.dart'
    as _i108;
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart'
    as _i678;
import 'package:gebha_driver/features/wallet/data/repo/wallet_data_source_imp.dart'
    as _i347;
import 'package:gebha_driver/features/wallet/data/repo/wallet_repo_imp.dart'
    as _i106;
import 'package:gebha_driver/features/wallet/domain/repo/wallet_data_source_interface.dart'
    as _i960;
import 'package:gebha_driver/features/wallet/domain/repo/wallet_repo_interface.dart'
    as _i384;
import 'package:gebha_driver/features/wallet/domain/use_case/get_earnings_use_case.dart'
    as _i131;
import 'package:gebha_driver/features/wallet/domain/use_case/request_deposit_use_case.dart'
    as _i264;
import 'package:gebha_driver/features/wallet/domain/use_case/take_deposit_photo_use_case.dart'
    as _i899;
import 'package:gebha_driver/features/wallet/domain/use_case/take_lost_deposit_photo_use_case.dart'
    as _i521;
import 'package:gebha_driver/features/wallet/domain/use_case/upload_deposit_photo_use_case.dart'
    as _i98;
import 'package:gebha_driver/features/wallet/domain/use_case/watch_frozen_use_case.dart'
    as _i85;
import 'package:gebha_driver/features/wallet/domain/use_case/watch_ledger_use_case.dart'
    as _i578;
import 'package:gebha_driver/features/wallet/domain/use_case/watch_settled_use_case.dart'
    as _i322;
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_requests_use_case.dart'
    as _i1061;
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_settings_use_case.dart'
    as _i511;
import 'package:gebha_driver/features/wallet/domain/use_case/watch_wallet_use_case.dart'
    as _i126;
import 'package:gebha_driver/features/wallet/presentation/view_model/debt_cubit.dart'
    as _i447;
import 'package:gebha_driver/features/wallet/presentation/view_model/deposit_cubit.dart'
    as _i246;
import 'package:gebha_driver/features/wallet/presentation/view_model/earnings_cubit.dart'
    as _i75;
import 'package:gebha_driver/features/wallet/presentation/view_model/earnings_entries_cubit.dart'
    as _i949;
import 'package:gebha_driver/features/wallet/presentation/view_model/frozen_cubit.dart'
    as _i43;
import 'package:gebha_driver/features/wallet/presentation/view_model/settlement_cubit.dart'
    as _i114;
import 'package:gebha_driver/features/wallet/presentation/view_model/statement_cubit.dart'
    as _i184;
import 'package:gebha_driver/features/wallet/presentation/view_model/wallet_cubit.dart'
    as _i691;
import 'package:gebha_driver/features/wallet/presentation/view_model/wallet_requests_cubit.dart'
    as _i716;
import 'package:get_it/get_it.dart' as _i174;
import 'package:http/http.dart' as _i519;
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
    gh.lazySingleton<_i519.Client>(() => registerModule.httpClient);
    gh.lazySingleton<_i478.AppNavigation>(() => _i478.AppNavigation());
    gh.lazySingleton<_i944.FleetSessionStore>(
      () => const _i944.FleetSessionStore(),
    );
    gh.lazySingleton<_i509.PhoneApps>(() => const _i509.PhoneApps());
    gh.lazySingleton<_i911.TrialConfig>(
      () =>
          _i911.TrialConfig(gh<_i974.FirebaseFirestore>(), gh<_i519.Client>()),
    );
    gh.lazySingleton<_i1073.ApplicationDataSource>(
      () => _i909.FirebaseApplicationDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i17.RouteMap>(() => const _i439.TileRouteMap());
    gh.lazySingleton<_i37.NotificationsDataSource>(
      () => _i547.FirebaseNotificationsDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i87.CallableClient>(
      () => _i87.CallableClient(
        gh<_i809.FirebaseFunctions>(),
        gh<_i911.TrialConfig>(),
      ),
    );
    gh.lazySingleton<_i910.PresenceDataSource>(
      () => _i543.FirestorePresenceDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i270.SignupDataSource>(
      () => _i403.FirebaseSignupDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
    );
    gh.lazySingleton<_i477.ShiftWorkDataSource>(
      () => _i68.FirebaseShiftWorkDataSource(
        gh<_i87.CallableClient>(),
        gh<_i519.Client>(),
      ),
    );
    gh.lazySingleton<_i154.ShiftTaskDataSource>(
      () => _i267.FirebaseShiftTaskDataSource(
        gh<_i87.CallableClient>(),
        gh<_i519.Client>(),
      ),
    );
    gh.lazySingleton<_i1063.TrialPhotos>(
      () => registerModule.trialPhotos(
        gh<_i911.TrialConfig>(),
        gh<_i519.Client>(),
      ),
    );
    gh.lazySingleton<_i583.PlaceStore>(() => const _i148.DevicePlaceStore());
    gh.lazySingleton<_i659.DeviceLocation>(
      () => const _i353.GeolocatorDeviceLocation(),
    );
    gh.lazySingleton<_i22.ChatDataSource>(
      () => _i70.FirebaseChatDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
    );
    gh.lazySingleton<_i465.ShiftOutbox>(() => const _i826.DeviceShiftOutbox());
    gh.lazySingleton<_i215.Session>(
      () => _i215.FirebaseSession(
        gh<_i59.FirebaseAuth>(),
        gh<_i944.FleetSessionStore>(),
      ),
    );
    gh.lazySingleton<_i287.AuthDataSource>(
      () => _i104.FirebaseAuthDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i283.PhotoUploader>(
      () => registerModule.photoUploader(gh<_i1063.TrialPhotos>()),
    );
    gh.lazySingleton<_i584.OrderPhotosDataSource>(
      () => registerModule.orderPhotos(gh<_i1063.TrialPhotos>()),
    );
    gh.factory<_i794.AccessCubit>(() => _i794.AccessCubit(gh<_i215.Session>()));
    gh.lazySingleton<_i440.FleetWorkdayDataSource>(
      () => _i268.FirebaseFleetWorkdayDataSource(
        gh<_i215.Session>(),
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
    );
    gh.lazySingleton<_i262.ShiftCodeDataSource>(
      () => _i984.FirebaseShiftCodeDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
    );
    gh.lazySingleton<_i310.ApplicationRepo>(
      () => _i294.ApplicationRepoImpl(gh<_i1073.ApplicationDataSource>()),
    );
    gh.lazySingleton<_i53.AppUpdateDataSource>(
      () => _i397.AppUpdateDataSourceImpl(),
    );
    gh.lazySingleton<_i928.ShiftTaskOutbox>(
      () => _i461.DeviceShiftTaskOutbox(),
    );
    gh.factory<_i100.WatchApplicationUseCase>(
      () => _i100.WatchApplicationUseCase(gh<_i310.ApplicationRepo>()),
    );
    gh.lazySingleton<_i811.VisitedStops>(
      () => _i847.DeviceVisitedStops(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i685.ChatOutbox>(
      () => _i797.DeviceChatOutbox(gh<_i59.FirebaseAuth>()),
    );
    gh.lazySingleton<_i295.ShiftWorkRepo>(
      () => _i699.ShiftWorkRepoImpl(
        gh<_i215.Session>(),
        gh<_i465.ShiftOutbox>(),
        gh<_i477.ShiftWorkDataSource>(),
      ),
    );
    gh.lazySingleton<_i975.TrackingDataSource>(
      () => _i1067.FirestoreTrackingDataSource(gh<_i974.FirebaseFirestore>()),
    );
    gh.factory<_i14.ApplicationCubit>(
      () => _i14.ApplicationCubit(
        gh<_i100.WatchApplicationUseCase>(),
        gh<_i215.Session>(),
      ),
    );
    gh.lazySingleton<_i105.PhotoCamera>(
      () => _i105.DevicePhotoCamera(gh<_i183.ImagePicker>()),
    );
    gh.lazySingleton<_i1033.PlaceDataSource>(
      () => _i234.FirebasePlaceDataSource(gh<_i87.CallableClient>()),
    );
    gh.lazySingleton<_i871.ChatRepo>(
      () =>
          _i996.ChatRepoImpl(gh<_i22.ChatDataSource>(), gh<_i685.ChatOutbox>()),
    );
    gh.factory<_i551.NotificationOpener>(
      () => _i551.NotificationOpener(
        gh<_i215.Session>(),
        gh<_i478.AppNavigation>(),
      ),
    );
    gh.lazySingleton<_i1072.PushDataSource>(
      () => _i914.FirebasePushDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i892.FirebaseMessaging>(),
      ),
    );
    gh.lazySingleton<_i328.ExpenseCamera>(
      () => _i756.DeviceExpenseCamera(gh<_i105.PhotoCamera>()),
    );
    gh.lazySingleton<_i88.ShiftCodeRepo>(
      () => _i867.ShiftCodeRepoImpl(gh<_i262.ShiftCodeDataSource>()),
    );
    gh.lazySingleton<_i963.SignupPhotoDataSource>(
      () => _i855.DeviceSignupPhotoDataSource(
        gh<_i105.PhotoCamera>(),
        gh<_i283.PhotoUploader>(),
      ),
    );
    gh.lazySingleton<_i18.ShiftTaskRepo>(
      () => _i932.ShiftTaskRepoImpl(
        gh<_i215.Session>(),
        gh<_i928.ShiftTaskOutbox>(),
        gh<_i154.ShiftTaskDataSource>(),
        gh<_i328.ExpenseCamera>(),
      ),
    );
    gh.factory<_i898.ForgetUnsentMessagesUseCase>(
      () => _i898.ForgetUnsentMessagesUseCase(gh<_i871.ChatRepo>()),
    );
    gh.factory<_i339.GetUnsentMessagesUseCase>(
      () => _i339.GetUnsentMessagesUseCase(gh<_i871.ChatRepo>()),
    );
    gh.factory<_i153.MarkMessagesReadUseCase>(
      () => _i153.MarkMessagesReadUseCase(gh<_i871.ChatRepo>()),
    );
    gh.factory<_i518.SendMessageUseCase>(
      () => _i518.SendMessageUseCase(gh<_i871.ChatRepo>()),
    );
    gh.factory<_i74.WatchMessagesUseCase>(
      () => _i74.WatchMessagesUseCase(gh<_i871.ChatRepo>()),
    );
    gh.lazySingleton<_i942.OrderPhotosRepo>(
      () => _i946.OrderPhotosRepoImpl(gh<_i584.OrderPhotosDataSource>()),
    );
    gh.factory<_i585.AddShiftWorkUseCase>(
      () => _i585.AddShiftWorkUseCase(gh<_i295.ShiftWorkRepo>()),
    );
    gh.factory<_i485.ForgetShiftWorkUseCase>(
      () => _i485.ForgetShiftWorkUseCase(gh<_i295.ShiftWorkRepo>()),
    );
    gh.factory<_i90.GetWaitingShiftWorkUseCase>(
      () => _i90.GetWaitingShiftWorkUseCase(gh<_i295.ShiftWorkRepo>()),
    );
    gh.factory<_i467.SendShiftWorkUseCase>(
      () => _i467.SendShiftWorkUseCase(gh<_i295.ShiftWorkRepo>()),
    );
    gh.factory<_i1066.WatchShiftWorkUseCase>(
      () => _i1066.WatchShiftWorkUseCase(gh<_i295.ShiftWorkRepo>()),
    );
    gh.lazySingleton<_i438.FleetWorkdayRepo>(
      () => _i19.FleetWorkdayRepoImpl(gh<_i440.FleetWorkdayDataSource>()),
    );
    gh.lazySingleton<_i102.NotificationsRepo>(
      () => _i441.NotificationsRepoImpl(gh<_i37.NotificationsDataSource>()),
    );
    gh.factory<_i160.SubmitVehicleFormCubit>(
      () => _i160.SubmitVehicleFormCubit(gh<_i585.AddShiftWorkUseCase>()),
    );
    gh.lazySingleton<_i452.SupportDataSource>(
      () => _i426.FirebaseSupportDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
    );
    gh.factory<_i784.MarkAllReadUseCase>(
      () => _i784.MarkAllReadUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.factory<_i296.MarkNotificationReadUseCase>(
      () => _i296.MarkNotificationReadUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.factory<_i597.WatchNotificationsUseCase>(
      () => _i597.WatchNotificationsUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.factory<_i893.WatchUnreadCountUseCase>(
      () => _i893.WatchUnreadCountUseCase(gh<_i102.NotificationsRepo>()),
    );
    gh.lazySingleton<_i947.OrdersDataSource>(
      () => _i97.FirebaseOrdersDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
        gh<_i105.PhotoCamera>(),
        gh<_i283.PhotoUploader>(),
      ),
    );
    gh.factory<_i639.UnreadCountCubit>(
      () => _i639.UnreadCountCubit(gh<_i893.WatchUnreadCountUseCase>()),
    );
    gh.factory<_i265.SignInWithShiftCodeUseCase>(
      () => _i265.SignInWithShiftCodeUseCase(gh<_i88.ShiftCodeRepo>()),
    );
    gh.factory<_i1059.WatchFleetEnabledUseCase>(
      () => _i1059.WatchFleetEnabledUseCase(gh<_i88.ShiftCodeRepo>()),
    );
    gh.lazySingleton<_i290.ErrandsDataSource>(
      () => _i673.FirebaseErrandsDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
        gh<_i105.PhotoCamera>(),
        gh<_i283.PhotoUploader>(),
      ),
    );
    gh.factory<_i155.AddShiftTaskUseCase>(
      () => _i155.AddShiftTaskUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i839.ConfirmTaskReadingUseCase>(
      () => _i839.ConfirmTaskReadingUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i930.GetShiftTasksUseCase>(
      () => _i930.GetShiftTasksUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i142.OpenExpenseDraftUseCase>(
      () => _i142.OpenExpenseDraftUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i925.RemoveShiftTaskUseCase>(
      () => _i925.RemoveShiftTaskUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i299.SaveExpenseDraftUseCase>(
      () => _i299.SaveExpenseDraftUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i257.SendShiftTasksUseCase>(
      () => _i257.SendShiftTasksUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i524.TakeExpensePhotoUseCase>(
      () => _i524.TakeExpensePhotoUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i1040.TakeLostExpensePhotoUseCase>(
      () => _i1040.TakeLostExpensePhotoUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i340.WatchTaskChangesUseCase>(
      () => _i340.WatchTaskChangesUseCase(gh<_i18.ShiftTaskRepo>()),
    );
    gh.factory<_i553.ShiftTasksCubit>(
      () => _i553.ShiftTasksCubit(
        gh<_i930.GetShiftTasksUseCase>(),
        gh<_i257.SendShiftTasksUseCase>(),
        gh<_i925.RemoveShiftTaskUseCase>(),
        gh<_i839.ConfirmTaskReadingUseCase>(),
        gh<_i340.WatchTaskChangesUseCase>(),
      ),
    );
    gh.factory<_i175.AddShiftTaskCubit>(
      () => _i175.AddShiftTaskCubit(gh<_i155.AddShiftTaskUseCase>()),
    );
    gh.lazySingleton<_i266.AuthRepo>(
      () => _i976.AuthRepoImpl(gh<_i287.AuthDataSource>()),
    );
    gh.lazySingleton<_i125.AccountDataSource>(
      () => _i913.FirebaseAccountDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i105.PhotoCamera>(),
        gh<_i283.PhotoUploader>(),
      ),
    );
    gh.lazySingleton<_i455.ErrandsRepo>(
      () => _i802.ErrandsRepoImpl(gh<_i290.ErrandsDataSource>()),
    );
    gh.lazySingleton<_i81.TrackingRepo>(
      () => _i520.TrackingRepoImpl(
        gh<_i659.DeviceLocation>(),
        gh<_i975.TrackingDataSource>(),
      ),
    );
    gh.lazySingleton<_i281.ShiftDataSource>(
      () => _i297.FirebaseShiftDataSource(
        gh<_i215.Session>(),
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
      ),
    );
    gh.factory<_i1055.GetOrderPhotoUseCase>(
      () => _i1055.GetOrderPhotoUseCase(gh<_i942.OrderPhotosRepo>()),
    );
    gh.lazySingleton<_i480.AppUpdateRepo>(
      () => _i937.AppUpdateRepoImpl(gh<_i53.AppUpdateDataSource>()),
    );
    gh.factory<_i151.GetVisitedStopsUseCase>(
      () => _i151.GetVisitedStopsUseCase(gh<_i811.VisitedStops>()),
    );
    gh.factory<_i67.SaveVisitedStopsUseCase>(
      () => _i67.SaveVisitedStopsUseCase(gh<_i811.VisitedStops>()),
    );
    gh.factory<_i89.ConfirmSettlementUseCase>(
      () => _i89.ConfirmSettlementUseCase(gh<_i438.FleetWorkdayRepo>()),
    );
    gh.factory<_i844.GetMyScoresUseCase>(
      () => _i844.GetMyScoresUseCase(gh<_i438.FleetWorkdayRepo>()),
    );
    gh.factory<_i468.GetShiftMoneyUseCase>(
      () => _i468.GetShiftMoneyUseCase(gh<_i438.FleetWorkdayRepo>()),
    );
    gh.factory<_i686.RefuseFleetOrderUseCase>(
      () => _i686.RefuseFleetOrderUseCase(gh<_i438.FleetWorkdayRepo>()),
    );
    gh.factory<_i977.WatchFleetOrdersUseCase>(
      () => _i977.WatchFleetOrdersUseCase(gh<_i438.FleetWorkdayRepo>()),
    );
    gh.factory<_i1046.WatchShiftRecordsUseCase>(
      () => _i1046.WatchShiftRecordsUseCase(gh<_i438.FleetWorkdayRepo>()),
    );
    gh.factory<_i383.WatchStatementsUseCase>(
      () => _i383.WatchStatementsUseCase(gh<_i438.FleetWorkdayRepo>()),
    );
    gh.lazySingleton<_i398.PushRepo>(
      () => _i948.PushRepoImpl(gh<_i1072.PushDataSource>()),
    );
    gh.lazySingleton<_i790.PlaceRepo>(
      () => _i707.PlaceRepoImpl(
        gh<_i215.Session>(),
        gh<_i583.PlaceStore>(),
        gh<_i1033.PlaceDataSource>(),
      ),
    );
    gh.lazySingleton<_i960.WalletDataSource>(
      () => _i347.FirebaseWalletDataSource(
        gh<_i59.FirebaseAuth>(),
        gh<_i974.FirebaseFirestore>(),
        gh<_i87.CallableClient>(),
        gh<_i105.PhotoCamera>(),
        gh<_i283.PhotoUploader>(),
      ),
    );
    gh.factory<_i985.CompleteProfileUseCase>(
      () => _i985.CompleteProfileUseCase(gh<_i266.AuthRepo>()),
    );
    gh.factory<_i208.ResendCodeUseCase>(
      () => _i208.ResendCodeUseCase(gh<_i266.AuthRepo>()),
    );
    gh.factory<_i715.ResetPasswordUseCase>(
      () => _i715.ResetPasswordUseCase(gh<_i266.AuthRepo>()),
    );
    gh.factory<_i84.SendResetCodeUseCase>(
      () => _i84.SendResetCodeUseCase(gh<_i266.AuthRepo>()),
    );
    gh.factory<_i32.SignInWithPasswordUseCase>(
      () => _i32.SignInWithPasswordUseCase(gh<_i266.AuthRepo>()),
    );
    gh.factory<_i1021.StartLoginUseCase>(
      () => _i1021.StartLoginUseCase(gh<_i266.AuthRepo>()),
    );
    gh.factory<_i96.VerifyCodeUseCase>(
      () => _i96.VerifyCodeUseCase(gh<_i266.AuthRepo>()),
    );
    gh.factory<_i375.ScoresCubit>(
      () => _i375.ScoresCubit(gh<_i844.GetMyScoresUseCase>()),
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
      () => _i1008.IsPushAllowedUseCase(gh<_i398.PushRepo>()),
    );
    gh.factory<_i687.RegisterDeviceUseCase>(
      () => _i687.RegisterDeviceUseCase(gh<_i398.PushRepo>()),
    );
    gh.factory<_i633.RequestPushPermissionOnceUseCase>(
      () => _i633.RequestPushPermissionOnceUseCase(gh<_i398.PushRepo>()),
    );
    gh.factory<_i31.RequestPushPermissionUseCase>(
      () => _i31.RequestPushPermissionUseCase(gh<_i398.PushRepo>()),
    );
    gh.factory<_i564.UnregisterDeviceUseCase>(
      () => _i564.UnregisterDeviceUseCase(gh<_i398.PushRepo>()),
    );
    gh.factory<_i336.WatchOpenedPushUseCase>(
      () => _i336.WatchOpenedPushUseCase(gh<_i398.PushRepo>()),
    );
    gh.factory<_i1022.WatchReceivedPushUseCase>(
      () => _i1022.WatchReceivedPushUseCase(gh<_i398.PushRepo>()),
    );
    gh.lazySingleton<_i532.VehiclePhotoDataSource>(
      () => _i312.DeviceVehiclePhotoDataSource(gh<_i105.PhotoCamera>()),
    );
    gh.factory<_i917.ShiftMoneyCubit>(
      () => _i917.ShiftMoneyCubit(gh<_i468.GetShiftMoneyUseCase>()),
    );
    gh.factory<_i895.ShiftOrdersCubit>(
      () => _i895.ShiftOrdersCubit(gh<_i977.WatchFleetOrdersUseCase>()),
    );
    gh.lazySingleton<_i704.SupportRepo>(
      () => _i1056.SupportRepoImpl(
        gh<_i452.SupportDataSource>(),
        gh<_i685.ChatOutbox>(),
      ),
    );
    gh.factory<_i621.StatementsCubit>(
      () => _i621.StatementsCubit(gh<_i383.WatchStatementsUseCase>()),
    );
    gh.factory<_i1048.SignOutUseCase>(
      () => _i1048.SignOutUseCase(
        gh<_i215.Session>(),
        gh<_i564.UnregisterDeviceUseCase>(),
        gh<_i687.RegisterDeviceUseCase>(),
      ),
    );
    gh.factory<_i929.ShiftRecordsCubit>(
      () => _i929.ShiftRecordsCubit(gh<_i1046.WatchShiftRecordsUseCase>()),
    );
    gh.factory<_i810.NotificationsCubit>(
      () => _i810.NotificationsCubit(
        gh<_i597.WatchNotificationsUseCase>(),
        gh<_i296.MarkNotificationReadUseCase>(),
        gh<_i784.MarkAllReadUseCase>(),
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
    gh.factory<_i442.FinishErrandUseCase>(
      () => _i442.FinishErrandUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i124.MakeOfferUseCase>(
      () => _i124.MakeOfferUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i1004.ReadServerClockUseCase>(
      () => _i1004.ReadServerClockUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i806.StartErrandUseCase>(
      () => _i806.StartErrandUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i827.TakeLostPhotoUseCase>(
      () => _i827.TakeLostPhotoUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i486.TakeProofPhotoUseCase>(
      () => _i486.TakeProofPhotoUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i864.UploadProofUseCase>(
      () => _i864.UploadProofUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i280.WatchErrandContactUseCase>(
      () => _i280.WatchErrandContactUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i6.WatchErrandUseCase>(
      () => _i6.WatchErrandUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i366.WatchMyOfferUseCase>(
      () => _i366.WatchMyOfferUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i329.WatchMyOffersUseCase>(
      () => _i329.WatchMyOffersUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i56.WatchOpenErrandsUseCase>(
      () => _i56.WatchOpenErrandsUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i931.WithdrawOfferUseCase>(
      () => _i931.WithdrawOfferUseCase(gh<_i455.ErrandsRepo>()),
    );
    gh.factory<_i60.RouteCubit>(
      () => _i60.RouteCubit(
        gh<_i151.GetVisitedStopsUseCase>(),
        gh<_i67.SaveVisitedStopsUseCase>(),
      ),
    );
    gh.factory<_i187.ShiftCodeCubit>(
      () => _i187.ShiftCodeCubit(gh<_i265.SignInWithShiftCodeUseCase>()),
    );
    gh.factory<_i404.ShiftWorkCubit>(
      () => _i404.ShiftWorkCubit(
        gh<_i90.GetWaitingShiftWorkUseCase>(),
        gh<_i467.SendShiftWorkUseCase>(),
        gh<_i1066.WatchShiftWorkUseCase>(),
      ),
    );
    gh.factory<_i475.ConfirmSettlementCubit>(
      () => _i475.ConfirmSettlementCubit(gh<_i89.ConfirmSettlementUseCase>()),
    );
    gh.lazySingleton<_i495.SignupRepo>(
      () => _i331.SignupRepoImpl(
        gh<_i270.SignupDataSource>(),
        gh<_i963.SignupPhotoDataSource>(),
      ),
    );
    gh.factory<_i358.FleetEnabledCubit>(
      () => _i358.FleetEnabledCubit(gh<_i1059.WatchFleetEnabledUseCase>()),
    );
    gh.factory<_i387.ServerClockCubit>(
      () => _i387.ServerClockCubit(gh<_i1004.ReadServerClockUseCase>()),
    );
    gh.factory<_i891.ErrandsCubit>(
      () => _i891.ErrandsCubit(gh<_i56.WatchOpenErrandsUseCase>()),
    );
    gh.lazySingleton<_i615.OrdersRepo>(
      () => _i574.OrdersRepoImpl(gh<_i947.OrdersDataSource>()),
    );
    gh.factory<_i149.ResetPasswordCubit>(
      () => _i149.ResetPasswordCubit(gh<_i715.ResetPasswordUseCase>()),
    );
    gh.factory<_i168.RecordPlaceUseCase>(
      () => _i168.RecordPlaceUseCase(gh<_i790.PlaceRepo>()),
    );
    gh.factory<_i360.ReportPlaceUseCase>(
      () => _i360.ReportPlaceUseCase(gh<_i790.PlaceRepo>()),
    );
    gh.factory<_i91.SendTrackUseCase>(
      () => _i91.SendTrackUseCase(gh<_i790.PlaceRepo>()),
    );
    gh.factory<_i919.SyncPlacesUseCase>(
      () => _i919.SyncPlacesUseCase(gh<_i790.PlaceRepo>()),
    );
    gh.factory<_i337.ForgetUnsentSupportUseCase>(
      () => _i337.ForgetUnsentSupportUseCase(gh<_i704.SupportRepo>()),
    );
    gh.factory<_i908.GetUnsentSupportUseCase>(
      () => _i908.GetUnsentSupportUseCase(gh<_i704.SupportRepo>()),
    );
    gh.factory<_i902.MarkSupportReadUseCase>(
      () => _i902.MarkSupportReadUseCase(gh<_i704.SupportRepo>()),
    );
    gh.factory<_i559.SendSupportMessageUseCase>(
      () => _i559.SendSupportMessageUseCase(gh<_i704.SupportRepo>()),
    );
    gh.factory<_i726.WatchSupportChatUseCase>(
      () => _i726.WatchSupportChatUseCase(gh<_i704.SupportRepo>()),
    );
    gh.factory<_i412.WatchSupportMessagesUseCase>(
      () => _i412.WatchSupportMessagesUseCase(gh<_i704.SupportRepo>()),
    );
    gh.factory<_i997.OfferErrandCubit>(
      () => _i997.OfferErrandCubit(gh<_i6.WatchErrandUseCase>()),
    );
    gh.factory<_i575.AcceptOrderUseCase>(
      () => _i575.AcceptOrderUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i690.AddDeliveryProofUseCase>(
      () => _i690.AddDeliveryProofUseCase(gh<_i615.OrdersRepo>()),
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
    gh.factory<_i61.ReportLockedCodeUseCase>(
      () => _i61.ReportLockedCodeUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i273.SubmitBillUseCase>(
      () => _i273.SubmitBillUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i665.TakeLostPhotoUseCase>(
      () => _i665.TakeLostPhotoUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i479.TakePhotoUseCase>(
      () => _i479.TakePhotoUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i21.UploadOrderPhotoUseCase>(
      () => _i21.UploadOrderPhotoUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i593.WatchAvailableOrderUseCase>(
      () => _i593.WatchAvailableOrderUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i346.WatchAvailableOrdersUseCase>(
      () => _i346.WatchAvailableOrdersUseCase(gh<_i615.OrdersRepo>()),
    );
    gh.factory<_i443.WatchMyOrdersUseCase>(
      () => _i443.WatchMyOrdersUseCase(gh<_i615.OrdersRepo>()),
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
    gh.lazySingleton<_i992.ShiftRepo>(
      () => _i745.ShiftRepoImpl(gh<_i281.ShiftDataSource>()),
    );
    gh.lazySingleton<_i243.VehicleFormRepo>(
      () => _i912.VehicleFormRepoImpl(
        gh<_i215.Session>(),
        gh<_i465.ShiftOutbox>(),
        gh<_i532.VehiclePhotoDataSource>(),
      ),
    );
    gh.factory<_i565.ReceivedPushCubit>(
      () => _i565.ReceivedPushCubit(
        gh<_i1022.WatchReceivedPushUseCase>(),
        gh<_i597.WatchNotificationsUseCase>(),
      ),
    );
    gh.factory<_i965.RefuseOrderCubit>(
      () => _i965.RefuseOrderCubit(gh<_i686.RefuseFleetOrderUseCase>()),
    );
    gh.factory<_i10.CheckAppUpdateUseCase>(
      () => _i10.CheckAppUpdateUseCase(gh<_i480.AppUpdateRepo>()),
    );
    gh.factory<_i389.DownloadAppUpdateUseCase>(
      () => _i389.DownloadAppUpdateUseCase(gh<_i480.AppUpdateRepo>()),
    );
    gh.factory<_i557.ExpenseFormCubit>(
      () => _i557.ExpenseFormCubit(
        gh<_i142.OpenExpenseDraftUseCase>(),
        gh<_i299.SaveExpenseDraftUseCase>(),
        gh<_i524.TakeExpensePhotoUseCase>(),
        gh<_i1040.TakeLostExpensePhotoUseCase>(),
        gh<_i284.CheckLocationAccessUseCase>(),
        gh<_i781.GetPositionUseCase>(),
      ),
    );
    gh.lazySingleton<_i971.AccountRepo>(
      () => _i502.AccountRepoImpl(gh<_i125.AccountDataSource>()),
    );
    gh.factory<_i792.SavedPhotoCubit>(
      () => _i792.SavedPhotoCubit(gh<_i1055.GetOrderPhotoUseCase>()),
    );
    gh.factory<_i807.LoginCubit>(
      () => _i807.LoginCubit(gh<_i1021.StartLoginUseCase>()),
    );
    gh.factory<_i634.RemoveProfilePhotoUseCase>(
      () => _i634.RemoveProfilePhotoUseCase(gh<_i971.AccountRepo>()),
    );
    gh.factory<_i571.SetNewOrdersUseCase>(
      () => _i571.SetNewOrdersUseCase(gh<_i971.AccountRepo>()),
    );
    gh.factory<_i566.SetProfilePhotoUseCase>(
      () => _i566.SetProfilePhotoUseCase(gh<_i971.AccountRepo>()),
    );
    gh.factory<_i147.TakeProfilePhotoUseCase>(
      () => _i147.TakeProfilePhotoUseCase(gh<_i971.AccountRepo>()),
    );
    gh.factory<_i123.WatchProfileUseCase>(
      () => _i123.WatchProfileUseCase(gh<_i971.AccountRepo>()),
    );
    gh.factory<_i890.OrdersBoardCubit>(
      () => _i890.OrdersBoardCubit(
        gh<_i346.WatchAvailableOrdersUseCase>(),
        gh<_i443.WatchMyOrdersUseCase>(),
      ),
    );
    gh.factory<_i410.PasswordCubit>(
      () => _i410.PasswordCubit(
        gh<_i32.SignInWithPasswordUseCase>(),
        gh<_i84.SendResetCodeUseCase>(),
      ),
    );
    gh.factory<_i504.ProofCubit>(
      () => _i504.ProofCubit(
        gh<_i486.TakeProofPhotoUseCase>(),
        gh<_i827.TakeLostPhotoUseCase>(),
        gh<_i864.UploadProofUseCase>(),
        gh<_i442.FinishErrandUseCase>(),
      ),
    );
    gh.factory<_i92.PushPermissionCubit>(
      () => _i92.PushPermissionCubit(
        gh<_i1008.IsPushAllowedUseCase>(),
        gh<_i31.RequestPushPermissionUseCase>(),
      ),
    );
    gh.factory<_i368.CancelReturnUseCase>(
      () => _i368.CancelReturnUseCase(
        gh<_i992.ShiftRepo>(),
        gh<_i295.ShiftWorkRepo>(),
      ),
    );
    gh.factory<_i129.StartReturnUseCase>(
      () => _i129.StartReturnUseCase(
        gh<_i992.ShiftRepo>(),
        gh<_i295.ShiftWorkRepo>(),
      ),
    );
    gh.factory<_i1018.OpenVehicleFormUseCase>(
      () => _i1018.OpenVehicleFormUseCase(gh<_i243.VehicleFormRepo>()),
    );
    gh.factory<_i539.SaveVehicleFormUseCase>(
      () => _i539.SaveVehicleFormUseCase(gh<_i243.VehicleFormRepo>()),
    );
    gh.factory<_i642.TakeLostVehiclePhotoUseCase>(
      () => _i642.TakeLostVehiclePhotoUseCase(gh<_i243.VehicleFormRepo>()),
    );
    gh.factory<_i298.TakeVehiclePhotoUseCase>(
      () => _i298.TakeVehiclePhotoUseCase(gh<_i243.VehicleFormRepo>()),
    );
    gh.lazySingleton<_i384.WalletRepo>(
      () => _i106.WalletRepoImpl(gh<_i960.WalletDataSource>()),
    );
    gh.factory<_i1003.ErrandCubit>(
      () => _i1003.ErrandCubit(
        gh<_i6.WatchErrandUseCase>(),
        gh<_i366.WatchMyOfferUseCase>(),
        gh<_i280.WatchErrandContactUseCase>(),
      ),
    );
    gh.factory<_i700.SignOutCubit>(
      () => _i700.SignOutCubit(gh<_i1048.SignOutUseCase>()),
    );
    gh.factory<_i217.PushCubit>(
      () => _i217.PushCubit(
        gh<_i687.RegisterDeviceUseCase>(),
        gh<_i336.WatchOpenedPushUseCase>(),
        gh<_i296.MarkNotificationReadUseCase>(),
        gh<_i633.RequestPushPermissionOnceUseCase>(),
      ),
    );
    gh.factory<_i808.ProfilePhotoCubit>(
      () => _i808.ProfilePhotoCubit(
        gh<_i147.TakeProfilePhotoUseCase>(),
        gh<_i566.SetProfilePhotoUseCase>(),
        gh<_i634.RemoveProfilePhotoUseCase>(),
      ),
    );
    gh.factory<_i894.VehicleReturnCubit>(
      () => _i894.VehicleReturnCubit(
        gh<_i129.StartReturnUseCase>(),
        gh<_i368.CancelReturnUseCase>(),
      ),
    );
    gh.factory<_i586.ChatCubit>(
      () => _i586.ChatCubit(
        gh<_i119.WatchOrderUseCase>(),
        gh<_i74.WatchMessagesUseCase>(),
        gh<_i518.SendMessageUseCase>(),
        gh<_i339.GetUnsentMessagesUseCase>(),
        gh<_i898.ForgetUnsentMessagesUseCase>(),
        gh<_i153.MarkMessagesReadUseCase>(),
      ),
    );
    gh.factory<_i212.MyOffersCubit>(
      () => _i212.MyOffersCubit(gh<_i329.WatchMyOffersUseCase>()),
    );
    gh.factory<_i812.OrderCubit>(
      () => _i812.OrderCubit(
        gh<_i119.WatchOrderUseCase>(),
        gh<_i508.WatchOrderItemsUseCase>(),
      ),
    );
    gh.lazySingleton<_i108.PresenceReporter>(
      () => _i108.PresenceReporter(
        gh<_i910.PresenceDataSource>(),
        gh<_i215.Session>(),
        gh<_i123.WatchProfileUseCase>(),
        gh<_i284.CheckLocationAccessUseCase>(),
        gh<_i781.GetPositionUseCase>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.factory<_i688.ErrandActionCubit>(
      () => _i688.ErrandActionCubit(
        gh<_i124.MakeOfferUseCase>(),
        gh<_i931.WithdrawOfferUseCase>(),
        gh<_i806.StartErrandUseCase>(),
      ),
    );
    gh.factory<_i760.AppUpdateCubit>(
      () => _i760.AppUpdateCubit(
        gh<_i10.CheckAppUpdateUseCase>(),
        gh<_i389.DownloadAppUpdateUseCase>(),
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
    gh.factory<_i107.UploadPhotoUseCase>(
      () => _i107.UploadPhotoUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i738.WatchApplicationUseCase>(
      () => _i738.WatchApplicationUseCase(gh<_i495.SignupRepo>()),
    );
    gh.factory<_i78.OrderPhotoCubit>(
      () => _i78.OrderPhotoCubit(
        gh<_i479.TakePhotoUseCase>(),
        gh<_i665.TakeLostPhotoUseCase>(),
        gh<_i21.UploadOrderPhotoUseCase>(),
        gh<_i690.AddDeliveryProofUseCase>(),
      ),
    );
    gh.factory<_i219.WatchFleetDriverUseCase>(
      () => _i219.WatchFleetDriverUseCase(gh<_i992.ShiftRepo>()),
    );
    gh.factory<_i311.WatchSessionEndsUseCase>(
      () => _i311.WatchSessionEndsUseCase(gh<_i992.ShiftRepo>()),
    );
    gh.factory<_i576.WatchShiftUseCase>(
      () => _i576.WatchShiftUseCase(gh<_i992.ShiftRepo>()),
    );
    gh.factory<_i462.OrderActionCubit>(
      () => _i462.OrderActionCubit(
        gh<_i575.AcceptOrderUseCase>(),
        gh<_i171.AdvanceOrderUseCase>(),
        gh<_i273.SubmitBillUseCase>(),
        gh<_i429.ProposeItemChangeUseCase>(),
        gh<_i753.WithdrawItemChangeUseCase>(),
        gh<_i128.ConfirmDeliveryUseCase>(),
        gh<_i61.ReportLockedCodeUseCase>(),
      ),
    );
    gh.factory<_i300.AccountCubit>(
      () => _i300.AccountCubit(
        gh<_i123.WatchProfileUseCase>(),
        gh<_i571.SetNewOrdersUseCase>(),
      ),
    );
    gh.factory<_i643.ShiftCubit>(
      () => _i643.ShiftCubit(
        gh<_i576.WatchShiftUseCase>(),
        gh<_i311.WatchSessionEndsUseCase>(),
        gh<_i215.Session>(),
      ),
    );
    gh.factory<_i993.ShiftPlacesCubit>(
      () => _i993.ShiftPlacesCubit(
        gh<_i919.SyncPlacesUseCase>(),
        gh<_i781.GetPositionUseCase>(),
        gh<_i168.RecordPlaceUseCase>(),
        gh<_i360.ReportPlaceUseCase>(),
        gh<_i91.SendTrackUseCase>(),
      ),
    );
    gh.factory<_i338.SupportChatCubit>(
      () => _i338.SupportChatCubit(
        gh<_i726.WatchSupportChatUseCase>(),
        gh<_i412.WatchSupportMessagesUseCase>(),
        gh<_i559.SendSupportMessageUseCase>(),
        gh<_i908.GetUnsentSupportUseCase>(),
        gh<_i337.ForgetUnsentSupportUseCase>(),
        gh<_i902.MarkSupportReadUseCase>(),
      ),
    );
    gh.factory<_i550.AvailableOrderCubit>(
      () => _i550.AvailableOrderCubit(gh<_i593.WatchAvailableOrderUseCase>()),
    );
    gh.factory<_i722.VehicleFormCubit>(
      () => _i722.VehicleFormCubit(
        gh<_i1018.OpenVehicleFormUseCase>(),
        gh<_i90.GetWaitingShiftWorkUseCase>(),
        gh<_i539.SaveVehicleFormUseCase>(),
        gh<_i298.TakeVehiclePhotoUseCase>(),
        gh<_i642.TakeLostVehiclePhotoUseCase>(),
        gh<_i284.CheckLocationAccessUseCase>(),
        gh<_i781.GetPositionUseCase>(),
      ),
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
        gh<_i107.UploadPhotoUseCase>(),
      ),
    );
    gh.factory<_i131.GetEarningsUseCase>(
      () => _i131.GetEarningsUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i264.RequestDepositUseCase>(
      () => _i264.RequestDepositUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i899.TakeDepositPhotoUseCase>(
      () => _i899.TakeDepositPhotoUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i521.TakeLostDepositPhotoUseCase>(
      () => _i521.TakeLostDepositPhotoUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i98.UploadDepositPhotoUseCase>(
      () => _i98.UploadDepositPhotoUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i85.WatchFrozenUseCase>(
      () => _i85.WatchFrozenUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i578.WatchLedgerUseCase>(
      () => _i578.WatchLedgerUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i322.WatchSettledUseCase>(
      () => _i322.WatchSettledUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i1061.WatchWalletRequestsUseCase>(
      () => _i1061.WatchWalletRequestsUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i511.WatchWalletSettingsUseCase>(
      () => _i511.WatchWalletSettingsUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i126.WatchWalletUseCase>(
      () => _i126.WatchWalletUseCase(gh<_i384.WalletRepo>()),
    );
    gh.factory<_i691.WalletCubit>(
      () => _i691.WalletCubit(
        gh<_i126.WatchWalletUseCase>(),
        gh<_i578.WatchLedgerUseCase>(),
        gh<_i85.WatchFrozenUseCase>(),
      ),
    );
    gh.factory<_i246.DepositCubit>(
      () => _i246.DepositCubit(
        gh<_i899.TakeDepositPhotoUseCase>(),
        gh<_i521.TakeLostDepositPhotoUseCase>(),
        gh<_i98.UploadDepositPhotoUseCase>(),
        gh<_i264.RequestDepositUseCase>(),
      ),
    );
    gh.factory<_i949.EarningsEntriesCubit>(
      () => _i949.EarningsEntriesCubit(gh<_i578.WatchLedgerUseCase>()),
    );
    gh.factory<_i184.StatementCubit>(
      () => _i184.StatementCubit(gh<_i578.WatchLedgerUseCase>()),
    );
    gh.factory<_i75.EarningsCubit>(
      () => _i75.EarningsCubit(gh<_i131.GetEarningsUseCase>()),
    );
    gh.factory<_i716.WalletRequestsCubit>(
      () => _i716.WalletRequestsCubit(gh<_i1061.WatchWalletRequestsUseCase>()),
    );
    gh.factory<_i43.FrozenCubit>(
      () => _i43.FrozenCubit(gh<_i85.WatchFrozenUseCase>()),
    );
    gh.factory<_i447.DebtCubit>(
      () => _i447.DebtCubit(
        gh<_i126.WatchWalletUseCase>(),
        gh<_i511.WatchWalletSettingsUseCase>(),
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
    gh.factory<_i522.FleetDriverCubit>(
      () => _i522.FleetDriverCubit(gh<_i219.WatchFleetDriverUseCase>()),
    );
    gh.factory<_i114.SettlementCubit>(
      () => _i114.SettlementCubit(gh<_i322.WatchSettledUseCase>()),
    );
    return this;
  }
}

class _$RegisterModule extends _i752.RegisterModule {}
