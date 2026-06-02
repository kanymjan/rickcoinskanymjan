import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ricoins/states/main_screen_state.dart';
import 'package:ricoins/ui/cabinet_page.dart';
import 'package:ricoins/ui/auth/login_page.dart';
import 'package:ricoins/ui/auth/registration_page.dart';
import 'package:ricoins/ui/info_page.dart';
import 'package:ricoins/ui/market_page.dart';
import 'package:ricoins/ui/offerta_page.dart';
import 'package:ricoins/ui/payment_page.dart';
import 'package:ricoins/components/pdf_viewer.dart';
import 'package:ricoins/components/word_viewer.dart';
import 'package:ricoins/ui/splash_page.dart';
import 'package:ricoins/ui/two_person_trade_page.dart';
import 'package:ricoins/ui/upload_scenario_page.dart';

class AppNavigation {
  static const String splash = '/';
  static const String home = '/home';
  static const String market = '/market';
  static const String cabinet = '/cabinet';
  static const String info_page = '/info_page';
  static const String offerta = '/offerta';
  static const String payment = '/payment';
  static const String login = '/login';
  static const String registration = '/registration';
  static const String pdfView = '/pdf_view';
  static const String wordView = '/word_view';
  static const String twoPersonTradePage = '/two_person_trade_page';
  static const String uploadScenario = '/upload_scenario';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;
    final List<String> protectedRoutes = [market, cabinet, payment, pdfView, uploadScenario];

    if (protectedRoutes.contains(settings.name) && !isLoggedIn) {
      return MaterialPageRoute(builder: (_) => LoginPage());
    }

    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => SplashPage());
      case login:
        return MaterialPageRoute(builder: (_) => LoginPage());
      case registration:
        return MaterialPageRoute(builder: (_) => RegistrationPage());
      case home:
        return MaterialPageRoute(builder: (_) => MainScreen());
      case market:
        return MaterialPageRoute(builder: (_) => MarketPage());
      case cabinet:
        return MaterialPageRoute(builder: (_) => CabinetPage());
      case info_page:
        return MaterialPageRoute(builder: (_) => const InfoPage());
      case offerta:
        return MaterialPageRoute(builder: (_) => OffertaPage());
      case payment:
        final args = (settings.arguments as Map<String, dynamic>?) ?? {};
        return MaterialPageRoute(builder: (_) => PaymentPage(
          partnerUid: args['partnerUid'] ?? '',
          passedAmount: args['passed_amount'] ?? 0,
          partnerNickname: args['partnerNickname'] ?? 'Partner',
          pageLable: args['pageLable'] ?? '',
        ));
      case uploadScenario:
        return MaterialPageRoute(builder: (_) => const UploadScenarioPage());
      case twoPersonTradePage:
        final args = (settings.arguments as Map<String, dynamic>?) ?? {};
        return MaterialPageRoute(builder: (_) => TwoPersonTradePage(
          nickname: args['nickname'].toString(),
          uid: args['uid'].toString(),
        ));
      case pdfView:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PDFViewScreen(
            url: args['url'],
            title: args['title'],
            authorId: args['authorId'],
          ),
        );
      case wordView:
        final argsW = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => WordReadingPage(
            url: argsW['url'],
            title: argsW['title'],
            authorId: argsW['authorId'],
          ),
        );

      default:
        return MaterialPageRoute(builder: (_) => MainScreen());
    }
  }
}