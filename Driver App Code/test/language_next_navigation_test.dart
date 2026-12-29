import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:stackfood_multivendor_driver/common/widgets/custom_button_widget.dart';
import 'package:stackfood_multivendor_driver/feature/language/controllers/localization_controller.dart';
import 'package:stackfood_multivendor_driver/feature/language/domain/models/language_model.dart';
import 'package:stackfood_multivendor_driver/feature/language/domain/services/language_service_interface.dart';
import 'package:stackfood_multivendor_driver/feature/language/screens/language_screen.dart';
import 'package:stackfood_multivendor_driver/feature/splash/controllers/splash_controller.dart';
import 'package:stackfood_multivendor_driver/feature/splash/domain/services/splash_service_interface.dart';
import 'package:stackfood_multivendor_driver/helper/route_helper.dart';

class _LanguageService implements LanguageServiceInterface {
  Locale saved = const Locale('en', 'US');

  @override
  Locale getLocaleFromSharedPref() => saved;

  @override
  int setSelectedLanguageIndex(List<LanguageModel> languages, Locale locale) =>
      languages.indexWhere((language) => language.languageCode == locale.languageCode);

  @override
  bool setLTR(Locale locale) => locale.languageCode != 'ar';

  @override
  void saveLanguage(Locale locale) => saved = locale;

  @override
  void updateHeader(Locale locale) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SplashService implements SplashServiceInterface {
  bool showIntro = true;

  @override
  void setLanguageIntro(bool intro) => showIntro = intro;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Arabic selection and Next open driver sign-in', (tester) async {
    final languageService = _LanguageService();
    final splashService = _SplashService();
    Get.put(LocalizationController(languageServiceInterface: languageService));
    Get.put(SplashController(splashServiceInterface: splashService));

    await tester.pumpWidget(GetBuilder<LocalizationController>(
      builder: (localization) => GetMaterialApp(
        locale: localization.locale,
        initialRoute: RouteHelper.language,
        getPages: [
          GetPage(name: RouteHelper.language, page: () => const ChooseLanguageScreen()),
          GetPage(name: RouteHelper.signIn, page: () => const Scaffold(body: Text('Driver sign-in reached'))),
        ],
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Arabic'), findsOneWidget);
    await tester.tap(find.text('Arabic'));
    await tester.pumpAndSettle();
    expect(languageService.saved.languageCode, 'ar');

    await tester.tap(find.byType(CustomButtonWidget));
    await tester.pumpAndSettle();

    expect(find.text('Driver sign-in reached'), findsOneWidget);
    expect(splashService.showIntro, isFalse);
    expect(languageService.saved.languageCode, 'ar');
    expect(Get.currentRoute, RouteHelper.signIn);
    Get.reset();
  });
}
