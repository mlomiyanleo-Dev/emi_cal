import 'package:emi_cal/app.dart';
import 'package:emi_cal/core/localization/locale_cubit.dart';
import 'package:emi_cal/core/localization/locale_preference_store.dart';
import 'package:emi_cal/core/localization/translation_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final catalog = await TranslationCatalog.loadFromBundle(rootBundle);
  final store = SharedPreferencesLocaleStore(
    await SharedPreferences.getInstance(),
  );
  runApp(
    EmiCalculatorApp(
      catalog: catalog,
      store: store,
      initialLocale: restoreLocale(store),
    ),
  );
}
