import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gebha_driver/core/l10n/app_texts.dart';
import 'package:gebha_driver/core/l10n/locale_cubit.dart';
import 'package:gebha_driver/core/l10n/place_texts.dart';
import 'package:gebha_driver/features/orders/domain/entities/driver_order.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_status.dart';
import 'package:gebha_driver/features/orders/domain/entities/order_type.dart';
import 'package:gebha_driver/features/orders/presentation/view/widget/driver_order_card.dart';
import 'package:gebha_driver/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Reads the file that ships with the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await PlaceTexts.load();
    AppTexts.current = lookupAppLocalizations(LocaleCubit.english);
  });
  tearDown(
    () => AppTexts.current = lookupAppLocalizations(LocaleCubit.fallback),
  );

  const address = 'شارع مسجد الهلال، بنها، جنب صيدلية نور';

  test('an address changes with the language', () {
    expect(
      PlaceTexts.show(address),
      'Al Helal Mosque Street, Banha, next to Nour Pharmacy',
    );
    AppTexts.current = lookupAppLocalizations(LocaleCubit.arabic);
    expect(PlaceTexts.show(address), address);
  });

  test('what the customer wrote stays', () {
    expect(PlaceTexts.show('الدور التالت، بنها'), 'الدور التالت, Banha');
    expect(PlaceTexts.show('بيت العيلة، الدور 3'), 'بيت العيلة، الدور 3');
  });

  test('the areas of errands are English', () {
    expect(PlaceTexts.show('مركز بنها'), 'Banha District');
    expect(PlaceTexts.show('كفر سعد'), 'Kafr Saad');
  });

  testWidgets('the card of an order shows its address in English', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: LocaleCubit.english,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: DriverOrderCard(
            order: const DriverOrder(
              id: '1',
              number: 5,
              type: OrderType.send,
              status: OrderStatus.accepted,
              deliveryAddress: address,
            ),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(
      find.textContaining('Al Helal Mosque Street, Banha, next to'),
      findsOneWidget,
    );
    expect(find.textContaining('شارع'), findsNothing);
  });

  test('the file has no Arabic value, phone number or home', () {
    final names = jsonDecode(
      File('assets/data/english_names.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final MapEntry(:key, :value) in names.entries) {
      expect(value, isNot(contains(RegExp('[\u0600-\u06FF]'))), reason: key);
      expect('$key $value', isNot(contains(RegExp(r'\d{7}'))), reason: key);
      expect(key, isNot(startsWith('منزل')));
    }
  });
}
