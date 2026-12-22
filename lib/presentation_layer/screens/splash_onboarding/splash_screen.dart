import 'dart:async';
import 'package:mika/presentation_layer/screens/splash_onboarding/onboarding_screen.dart';
import 'package:flutter/material.dart';
import '../../../data_layer/cash/cash.dart';
import '../../components/constant/constant.dart';
import '../../layout/layout_screen.dart';
import '../user_screen/login_screen/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      final savedToken = CachHelper.getData(key: 'token');
      final Widget startApp;

      if (savedToken is String && savedToken.isNotEmpty) {
        token = savedToken;
        startApp = LayoutScreen();
      } else {
        token = '';
        startApp = CachHelper.getData(key: 'isPassed') == true
            ? LoginScreen()
            : const OnBoarding();
      }

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => startApp),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Container(
          width: 200,
          height: 200,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            color: Theme.of(context).backgroundColor,
          ),
          child: Center(
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
