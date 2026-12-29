import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/di/service_locator.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/networking/result_api.dart';
import 'package:gebha_driver/core/routes/app_routes.dart';
import 'package:gebha_driver/core/session/session.dart';
import 'package:gebha_driver/core/theme/theme_mode_cubit.dart';
import 'package:gebha_driver/core/utils/formatters.dart';
import 'package:gebha_driver/features/account/domain/entities/driver_profile.dart';
import 'package:gebha_driver/features/orders/domain/entities/available_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/wallet/domain/entities/wallet.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';
import 'package:gebha_driver/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fake_errands.dart';
import '../fake_wallet.dart';
import '../fakes.dart';

final AppLocalizations ar = lookupAppLocalizations(LocaleCubit.arabic);
final AppLocalizations en = lookupAppLocalizations(LocaleCubit.english);

/// Every text on the screen that has an Arabic letter.
List<String> arabicOnScreen(WidgetTester tester) => [
  for (final widget in tester.widgetList<RichText>(find.byType(RichText)))
    if (widget.text.toPlainText() case final text
        when text.contains(RegExp(r'[\u0600-\u06FF]')))
      text,
];

TextDirection directionOf(WidgetTester tester) =>
    Directionality.of(tester.element(find.byType(Scaffold).last));

void main() {
  late DriverHarness app;

  setUp(() => app = DriverHarness());
  tearDown(serviceLocator.reset);

  testWidgets('the app opens in Arabic, right to left', (tester) async {
    await app.open(tester);
    expect(find.text(ar.loginSubtitle), findsOneWidget);
    expect(directionOf(tester), TextDirection.rtl);
  });

  testWidgets('a new language applies at once and is kept', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    app.account.profile = const Success(
      DriverProfile(name: 'Omar', phone: '+201001234567'),
    );
    app.orders.available = const [
      AvailableOrder(
        id: '1',
        number: 5,
        type: OrderType.buy,
        title: 'Bread',
        pickupAddress: 'Main street',
        deliveryFee: 2500,
        itemCount: 3,
        distanceMeters: 1200,
      ),
    ];
    app.errands.errands = {'a': errand('a', title: 'Parcel')};
    app.wallet
      ..wallet = const Success(Wallet(balance: -17500, cash: 20000))
      ..entries = [orderEntry('b')];
    await app.open(tester, access: AccountAccess.driver);
    // Every tab is built, so each one has to change while it is hidden.
    for (final tab in [ar.tabErrands, ar.tabWallet, ar.tabAccount]) {
      await tapText(tester, tab);
    }

    await tapText(tester, ar.languageEnglish);
    expect(directionOf(tester), TextDirection.ltr);
    expect(texts.localeName, 'en');
    // Its own name, for a user who cannot read English.
    expect(arabicOnScreen(tester).toSet(), {ar.languageArabic});
    await tapText(tester, en.tabWallet);
    expect(arabicOnScreen(tester), isEmpty);
    await tapText(tester, en.tabAvailable);
    expect(find.textContaining(formatPrice(2500)), findsWidgets);
    expect(arabicOnScreen(tester), isEmpty);

    // Reopened: a new app that reads what was saved.
    await tester.pumpWidget(const SizedBox());
    final saved = await LocaleCubit.load();
    addTearDown(saved.close);
    expect(saved.state, LocaleCubit.english);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeModeCubit>.value(value: app.themeMode),
          BlocProvider.value(value: saved),
        ],
        child: const GebhaDriver(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text(en.tabWallet), findsOneWidget);
    expect(directionOf(tester), TextDirection.ltr);

    // And back.
    await tapText(tester, en.tabAccount);
    await tapText(tester, ar.languageArabic);
    expect(directionOf(tester), TextDirection.rtl);
    expect(find.text(ar.tabWallet), findsOneWidget);
    final storage = await SharedPreferences.getInstance();
    expect(storage.getString('locale'), 'ar');
  });

  testWidgets('a screen above the account changes too', (tester) async {
    await app.open(tester, access: AccountAccess.driver);
    app.navigation.navigatorKey.currentState!.pushNamed(AppRoutes.statement);
    await tester.pumpAndSettle();
    await app.locale.choose(LocaleCubit.english);
    await tester.pumpAndSettle();
    expect(arabicOnScreen(tester), isEmpty);
    expect(directionOf(tester), TextDirection.ltr);
  });

  test('an unknown saved language opens the app in Arabic', () async {
    SharedPreferences.setMockInitialValues({'locale': 'fr'});
    final locale = await LocaleCubit.load();
    addTearDown(locale.close);
    expect(locale.state, LocaleCubit.arabic);
  });

  test('prices, times and distances follow the language', () {
    addTearDown(() => AppTexts.current = ar);
    final now = DateTime(2026, 12, 28, 12);
    final morning = DateTime(2026, 12, 28, 9, 2);
    final old = DateTime(2026, 11, 3, 18, 30);
    List<String> read() => [
      for (final text in [
        formatPrice(2050),
        formatOrderTime(morning, now: now),
        formatOrderTime(old, now: now),
        formatDistance(430),
        formatDistance(3210),
      ])
        text.replaceAll(RegExp('[\u2066\u2069]'), ''),
    ];

    AppTexts.current = ar;
    expect(read(), [
      '20.50 ج.م',
      'النهاردة 9:02 ص',
      '3/11/2026 6:30 م',
      '450 متر',
      '3.2 كم',
    ]);
    AppTexts.current = en;
    expect(read(), [
      '20.50 EGP',
      'Today 9:02 AM',
      '3/11/2026 6:30 PM',
      '450 m',
      '3.2 km',
    ]);
  });
}
