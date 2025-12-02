import 'dart:async';
import 'package:flutter/material.dart';
import 'package:oasis_barcode/Views/dashboard_page.dart';
import 'package:oasis_barcode/Views/login_page.dart';
import 'package:oasis_barcode/Views/warehouse/warehouse_page.dart';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(duration: const Duration(seconds: 3), vsync: this)
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Checks login status and expiry
  Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool("isLoggedIn") ?? false;

    if (isLoggedIn) {
      int loginTime = prefs.getInt("loginTime") ?? 0;
      DateTime loginDate = DateTime.fromMillisecondsSinceEpoch(loginTime);

      // Expire login after 7 days
      if (DateTime.now().difference(loginDate).inDays >= 7) {
        await prefs.setBool("isLoggedIn", false);
        isLoggedIn = false;
      }
    }

    return isLoggedIn;
  }

  @override
  void initState() {
    super.initState();

    // Wait and then navigate
    Timer(const Duration(seconds: 2), () async {
      bool isLoggedIn = await checkLoginStatus();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              isLoggedIn ? const DashboardPage() : const LoginPage(),
        ),
      );
    });
  }

   @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedBuilder(
              animation: _controller,
              child: Container(
                height: 200,
                width: 200,
                child: const Center(
                  child: Image(image: AssetImage('images/virus.png')),
                ),
              ),
              builder: (BuildContext context, Widget? child) {
                return Transform.rotate(
                  angle: _controller.value * 2.0 * math.pi,
                  child: child,
                );
              }),
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.08,
          ),
          const Align(
            alignment: Alignment.center,
            child: Text(
              "Zii Zii Island",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25),
            ),
          )
        ],
      )),
    );
  }

}
