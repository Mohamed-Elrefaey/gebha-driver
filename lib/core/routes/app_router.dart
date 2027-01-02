import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/l10n.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/features/access/presentation/view/screens/waiting_approval_screen.dart';
import 'package:gebha_driver/features/access/presentation/view_model/access_cubit.dart';
import 'package:gebha_driver/features/access/presentation/view_model/application_cubit.dart';
import 'package:gebha_driver/features/account/presentation/view/screens/edit_profile_screen.dart';
import 'package:gebha_driver/features/account/presentation/view_model/account_cubit.dart';
import 'package:gebha_driver/features/account/presentation/view_model/profile_photo_cubit.dart';
import 'package:gebha_driver/features/app_section/view/app_section_screen.dart';
import 'package:gebha_driver/features/app_section/view_model/app_section_cubit.dart';
import 'package:gebha_driver/features/app_update/presentation/view/widget/app_update_notice.dart';
import 'package:gebha_driver/features/auth/domain/entities/phone_verification.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/complete_profile_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/login_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/password_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/reset_password_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/terms_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view/screens/verify_phone_screen.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/complete_profile_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/login_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/password_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/reset_password_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/sign_out_cubit.dart';
import 'package:gebha_driver/features/auth/presentation/view_model/verify_phone_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view/screens/notifications_screen.dart';
import 'package:gebha_driver/features/notifications/presentation/view/widget/push_listener.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/notifications_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/push_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/push_permission_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/received_push_cubit.dart';
import 'package:gebha_driver/features/notifications/presentation/view_model/unread_count_cubit.dart';
import 'package:gebha_driver/features/chat/presentation/view/screens/chat_screen.dart';
import 'package:gebha_driver/features/chat/presentation/view_model/chat_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view/screens/errand_proof_screen.dart';
import 'package:gebha_driver/features/errands/presentation/view/screens/errand_screen.dart';
import 'package:gebha_driver/features/errands/presentation/view/screens/my_offers_screen.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errand_action_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errand_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/errands_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/my_offers_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/proof_cubit.dart';
import 'package:gebha_driver/features/errands/presentation/view_model/server_clock_cubit.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/available_order_screen.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/confirm_delivery_screen.dart';
import 'package:gebha_driver/features/orders/domain/entities/bill_request.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/order_bill_screen.dart';
import 'package:gebha_driver/features/orders/presentation/view/screens/order_screen.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/available_order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_action_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/order_photo_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/orders_board_cubit.dart';
import 'package:gebha_driver/features/orders/presentation/view_model/route_cubit.dart';
import 'package:gebha_driver/features/fleet/domain/entities/shift_work.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_code_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_settings_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/vehicle_form_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_driver_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/fleet_enabled_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_code_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/scores_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_work_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/submit_vehicle_form_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_form_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/vehicle_return_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/expense_form_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/shift_money_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/screens/statements_screen.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/refuse_order_button.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/add_shift_task_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/confirm_settlement_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/expense_form_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_money_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_orders_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view/widget/shift_places.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_places_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_records_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/shift_tasks_cubit.dart';
import 'package:gebha_driver/features/fleet/presentation/view_model/statements_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view/screens/signup_screen.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/save_draft_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/signup_photos_cubit.dart';
import 'package:gebha_driver/features/signup/presentation/view_model/submit_application_cubit.dart';
import 'package:gebha_driver/features/tracking/presentation/view_model/location_cubit.dart';
import 'package:gebha_driver/features/splash/presentation/view/screens/splash_screen.dart';
import 'package:gebha_driver/features/support/presentation/view/screens/support_chat_screen.dart';
import 'package:gebha_driver/features/support/presentation/view_model/support_chat_cubit.dart';
import 'package:gebha_driver/features/wallet/domain/entities/ledger_entry.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/deposit_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/earnings_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/frozen_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/settlement_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view/screens/statement_screen.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/debt_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/deposit_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/earnings_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/earnings_entries_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/frozen_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/settlement_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/statement_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/wallet_cubit.dart';
import 'package:gebha_driver/features/wallet/presentation/view_model/wallet_requests_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the screen of every route in [AppRoutes].
abstract final class AppRouter {
  static final Map<String, WidgetBuilder> _routes = {
    AppRoutes.splash: (_) => _splash(const Duration(seconds: 2)),
    AppRoutes.opening: (_) => _splash(Duration.zero),
    AppRoutes.login: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<LoginCubit>()),
        BlocProvider(
          create: (_) => serviceLocator<FleetEnabledCubit>()..load(),
        ),
      ],
      child: LoginScreen(notice: serviceLocator<Session>().endMessage),
    ),
    AppRoutes.shiftCode: (_) => BlocProvider(
      create: (_) => serviceLocator<ShiftCodeCubit>(),
      child: const ShiftCodeScreen(),
    ),
    AppRoutes.shift: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<ShiftCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<FleetDriverCubit>()..load()),
        BlocProvider(
          // Sends what was left when the app was closed, whatever is on screen.
          lazy: false,
          create: (_) => serviceLocator<ShiftWorkCubit>()..send(),
        ),
        BlocProvider.value(value: serviceLocator<LocationCubit>()),
        BlocProvider(create: (_) => serviceLocator<ShiftOrdersCubit>()),
        BlocProvider(create: (_) => serviceLocator<ShiftMoneyCubit>()),
        BlocProvider(
          lazy: false,
          create: (_) => serviceLocator<ShiftTasksCubit>()..send(),
        ),
        BlocProvider(create: (_) => serviceLocator<AddShiftTaskCubit>()),
        BlocProvider(create: (_) => serviceLocator<ShiftPlacesCubit>()),
        BlocProvider(
          lazy: false,
          create: (_) => serviceLocator<PushCubit>()
            ..start()
            ..askPermission(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => serviceLocator<ReceivedPushCubit>()..start(),
        ),
      ],
      child: const AppUpdateNotice(
        child: PushListener(child: ShiftPlaces(child: ShiftScreen())),
      ),
    ),
    AppRoutes.shiftMoney: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<ShiftCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<ShiftMoneyCubit>()..load()),
        BlocProvider(
          create: (_) => serviceLocator<ShiftRecordsCubit>()..load(),
        ),
        BlocProvider(create: (_) => serviceLocator<ShiftTasksCubit>()..send()),
        BlocProvider(create: (_) => serviceLocator<AddShiftTaskCubit>()),
        BlocProvider(create: (_) => serviceLocator<ConfirmSettlementCubit>()),
      ],
      child: const ShiftMoneyScreen(),
    ),
    AppRoutes.shiftExpense: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<ExpenseFormCubit>()..load()),
        BlocProvider(
          create: (_) => serviceLocator<ShiftRecordsCubit>()..load(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => serviceLocator<ShiftTasksCubit>()..send(),
        ),
        BlocProvider(create: (_) => serviceLocator<AddShiftTaskCubit>()),
      ],
      child: const ExpenseFormScreen(),
    ),
    AppRoutes.shiftStatements: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<StatementsCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<ScoresCubit>()..load()),
      ],
      child: const StatementsScreen(),
    ),
    AppRoutes.editProfile: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<AccountCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<ProfilePhotoCubit>()),
      ],
      child: const EditProfileScreen(),
    ),
    AppRoutes.shiftSettings: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<ShiftCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<VehicleReturnCubit>()),
      ],
      child: const ShiftSettingsScreen(),
    ),
    AppRoutes.vehicleForm: (context) => _withArguments<ShiftStage>(
      context,
      (stage) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: serviceLocator<LocationCubit>()),
          BlocProvider(create: (_) => serviceLocator<ShiftCubit>()..load()),
          BlocProvider(
            create: (_) => serviceLocator<VehicleFormCubit>()..load(stage),
          ),
          BlocProvider(create: (_) => serviceLocator<SubmitVehicleFormCubit>()),
        ],
        child: VehicleFormScreen(stage: stage),
      ),
    ),
    AppRoutes.password: (context) => BlocProvider(
      create: (_) => serviceLocator<PasswordCubit>(),
      child: _withArguments<PasswordRequired>(
        context,
        (step) => PasswordScreen(phoneNumber: step.phoneNumber),
      ),
    ),
    AppRoutes.verifyPhone: (context) => BlocProvider(
      create: (_) => serviceLocator<VerifyPhoneCubit>(),
      child: _withArguments<CodeSent>(
        context,
        (codeSent) => VerifyPhoneScreen(codeSent: codeSent),
      ),
    ),
    AppRoutes.verifyReset: (context) => BlocProvider(
      create: (_) => serviceLocator<VerifyPhoneCubit>(),
      child: _withArguments<CodeSent>(
        context,
        (codeSent) =>
            VerifyPhoneScreen(codeSent: codeSent, isPasswordReset: true),
      ),
    ),
    AppRoutes.resetPassword: (_) => BlocProvider(
      create: (_) => serviceLocator<ResetPasswordCubit>(),
      child: const ResetPasswordScreen(),
    ),
    AppRoutes.completeProfile: (_) => BlocProvider(
      create: (_) => serviceLocator<CompleteProfileCubit>(),
      child: const CompleteProfileScreen(),
    ),
    AppRoutes.terms: (context) => TermsScreen(
      readOnly: ModalRoute.settingsOf(context)?.arguments == true,
    ),
    AppRoutes.waitingApproval: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<ApplicationCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<AccessCubit>()),
        BlocProvider(create: (_) => serviceLocator<SignOutCubit>()),
        BlocProvider(
          // Must run even though nothing reads it at first.
          lazy: false,
          create: (_) => serviceLocator<PushCubit>()..start(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => serviceLocator<ReceivedPushCubit>()..start(),
        ),
      ],
      child: const PushListener(child: WaitingApprovalScreen()),
    ),
    AppRoutes.signup: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<SignupCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<SignupPhotosCubit>()),
        BlocProvider(create: (_) => serviceLocator<SaveDraftCubit>()),
        BlocProvider(create: (_) => serviceLocator<SubmitApplicationCubit>()),
      ],
      child: const SignupScreen(),
    ),
    AppRoutes.home: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<AppSectionCubit>()),
        BlocProvider(create: (_) => serviceLocator<OrdersBoardCubit>()..load()),
        BlocProvider.value(value: serviceLocator<LocationCubit>()),
        BlocProvider(create: (_) => serviceLocator<AccountCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<SignOutCubit>()),
        BlocProvider(create: (_) => serviceLocator<UnreadCountCubit>()..load()),
        BlocProvider(
          lazy: false,
          create: (_) => serviceLocator<PushCubit>()
            ..start()
            ..askPermission(),
        ),
        BlocProvider(
          lazy: false,
          create: (_) => serviceLocator<ReceivedPushCubit>()..start(),
        ),
        BlocProvider(create: (_) => serviceLocator<ErrandsCubit>()),
        BlocProvider(create: (_) => serviceLocator<WalletCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<DebtCubit>()..load()),
      ],
      child: const AppUpdateNotice(
        child: PushListener(child: AppSectionScreen()),
      ),
    ),
    AppRoutes.notifications: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => serviceLocator<NotificationsCubit>()..load(),
        ),
        BlocProvider(
          create: (_) => serviceLocator<PushPermissionCubit>()..load(),
        ),
        BlocProvider(create: (_) => serviceLocator<UnreadCountCubit>()..load()),
      ],
      child: const NotificationsScreen(),
    ),
    AppRoutes.availableOrder: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<AvailableOrderCubit>()),
        BlocProvider.value(value: serviceLocator<LocationCubit>()),
        _orderActions,
      ],
      child: _withArguments<Object>(
        context,
        (order) => switch (order) {
          AvailableOrder(:final id) => AvailableOrderScreen(
            orderId: id,
            order: order,
          ),
          final String id => AvailableOrderScreen(orderId: id),
          _ => const _NotReadyPage(),
        },
      ),
    ),
    AppRoutes.order: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<OrderCubit>()),
        BlocProvider(create: (_) => serviceLocator<RouteCubit>()),
        BlocProvider.value(value: serviceLocator<LocationCubit>()),
        _orderActions,
      ],
      child: _withArguments<String>(
        context,
        (orderId) => OrderScreen(
          orderId: orderId,
          refuse: _isFleetDriver ? RefuseOrderButton(orderId: orderId) : null,
        ),
      ),
    ),
    AppRoutes.orderBill: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<OrderCubit>()),
        BlocProvider(create: (_) => serviceLocator<OrderPhotoCubit>()),
        _orderActions,
      ],
      child: _withArguments<BillRequest>(
        context,
        (request) => OrderBillScreen(request: request),
      ),
    ),
    AppRoutes.confirmDelivery: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<OrderPhotoCubit>()),
        _orderActions,
      ],
      child: _withArguments<String>(
        context,
        (orderId) => ConfirmDeliveryScreen(
          orderId: orderId,
          // The support chat and complaints are closed to Gebha's drivers.
          canTellSupport: !_isFleetDriver,
        ),
      ),
    ),
    AppRoutes.chat: (context) => BlocProvider(
      create: (_) => serviceLocator<ChatCubit>(),
      child: _withArguments<String>(
        context,
        (orderId) => ChatScreen(orderId: orderId),
      ),
    ),
    AppRoutes.supportChat: (_) => BlocProvider(
      create: (_) => serviceLocator<SupportChatCubit>(),
      child: const SupportChatScreen(),
    ),
    AppRoutes.errand: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<ErrandCubit>()),
        BlocProvider(create: (_) => serviceLocator<ErrandActionCubit>()),
        BlocProvider(create: (_) => serviceLocator<ServerClockCubit>()),
      ],
      child: _withArguments<String>(
        context,
        (errandId) => ErrandScreen(errandId: errandId),
      ),
    ),
    AppRoutes.errandProof: (context) => BlocProvider(
      create: (_) => serviceLocator<ProofCubit>(),
      child: _withArguments<String>(
        context,
        (errandId) => ErrandProofScreen(errandId: errandId),
      ),
    ),
    AppRoutes.statement: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<StatementCubit>()..load()),
        BlocProvider(create: (_) => serviceLocator<FrozenCubit>()..load()),
      ],
      child: const StatementScreen(),
    ),
    AppRoutes.earnings: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<EarningsCubit>()..load()),
        BlocProvider(
          create: (_) => serviceLocator<EarningsEntriesCubit>()..load(),
        ),
      ],
      child: const EarningsScreen(),
    ),
    AppRoutes.deposit: (context) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<DepositCubit>()),
        BlocProvider(create: (_) => serviceLocator<DebtCubit>()..load()),
        BlocProvider(
          create: (_) => serviceLocator<WalletRequestsCubit>()..load(),
        ),
      ],
      child: DepositScreen(
        amount: switch (ModalRoute.settingsOf(context)?.arguments) {
          final int amount => amount,
          _ => null,
        },
      ),
    ),
    AppRoutes.frozen: (_) => BlocProvider(
      create: (_) => serviceLocator<FrozenCubit>()..load(),
      child: const FrozenScreen(),
    ),
    AppRoutes.settlement: (context) => BlocProvider(
      create: (_) => serviceLocator<SettlementCubit>(),
      child: _withArguments<LedgerEntry>(
        context,
        (settlement) => SettlementScreen(settlement: settlement),
      ),
    ),
    AppRoutes.myOffers: (_) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => serviceLocator<MyOffersCubit>()),
        BlocProvider(create: (_) => serviceLocator<ServerClockCubit>()),
      ],
      child: const MyOffersScreen(),
    ),
  };

  static BlocProvider<OrderActionCubit> get _orderActions =>
      BlocProvider(create: (_) => serviceLocator<OrderActionCubit>());

  static Widget _splash(Duration duration) => BlocProvider(
    create: (_) => serviceLocator<AccessCubit>()..check(),
    child: SplashScreen(duration: duration),
  );

  static bool get _isFleetDriver =>
      serviceLocator<Session>().access == AccountAccess.fleetDriver;

  /// A route that is not listed here is only for independent drivers.
  static bool _isAllowed(String? name, AccountAccess access) => switch (name) {
    AppRoutes.splash ||
    AppRoutes.opening ||
    AppRoutes.login ||
    AppRoutes.password ||
    AppRoutes.verifyPhone ||
    AppRoutes.verifyReset ||
    AppRoutes.shiftCode ||
    AppRoutes.terms => true,
    AppRoutes.resetPassword =>
      access != AccountAccess.signedOut && access != AccountAccess.fleetDriver,
    AppRoutes.completeProfile => access == AccountAccess.newUser,
    AppRoutes.waitingApproval ||
    AppRoutes.signup => access == AccountAccess.notDriver,
    AppRoutes.shift ||
    AppRoutes.shiftSettings ||
    AppRoutes.vehicleForm ||
    AppRoutes.shiftMoney ||
    AppRoutes.shiftExpense ||
    AppRoutes.shiftStatements => access == AccountAccess.fleetDriver,
    AppRoutes.order ||
    AppRoutes.orderBill ||
    AppRoutes.confirmDelivery ||
    AppRoutes.chat =>
      access == AccountAccess.driver || access == AccountAccess.fleetDriver,
    _ => access == AccountAccess.driver,
  };

  /// Opens the account's own first screen in place of a route it may not open.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    // Flutter also asks for "/", which this app does not have.
    if (settings.name == Navigator.defaultRouteName) return null;
    final access = serviceLocator<Session>().access;
    final allowed = _isAllowed(settings.name, access)
        ? settings
        : RouteSettings(name: AppRoutes.startOf(access));
    return MaterialPageRoute<dynamic>(
      settings: allowed,
      builder: _routes[allowed.name] ?? (_) => const _NotReadyPage(),
    );
  }

  /// Builds a screen from the route's argument, which must be a [T].
  static Widget _withArguments<T extends Object>(
    BuildContext context,
    Widget Function(T arguments) build,
  ) => switch (ModalRoute.settingsOf(context)?.arguments) {
    final T arguments => build(arguments),
    _ => const _NotReadyPage(),
  };
}

class _NotReadyPage extends StatelessWidget {
  const _NotReadyPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(child: Text(context.l10n.pageNotReady)),
  );
}
