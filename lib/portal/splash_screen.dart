

import 'dart:async';
import 'package:driver/portal/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../color/colors.dart';
import '../home/home.dart';
import '../service/tokenservice/tokenservice.dart';
import 'change_password.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  TokenService?  tokenService = TokenService();

  @override
  void initState() {

    super.initState();
    Timer(
        const Duration(seconds: 5), goToPage);
  }

  goToPage(){
    dynamic user =  tokenService!.getUser();
    print(user);
    if(user != null && user['roleCd']!=null){
      if(user['appUserSno'] != null && (user['isPassword']==true || user['isPassword']==null)) {
        var data = {};
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const Home()));
      }else{
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => const ChangePassword()));
      }
    } else{
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) =>  const LoginPage()));
    }

  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: white,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 1200),
        opacity: 1,
        child: Center(
          child: Container(
            height: 140.0,
            width: 140.0,
            // decoration: BoxDecoration(
            //     // shape: BoxShape.circle,
            //     color: Colors.white,
            //     boxShadow: [
            //       BoxShadow(
            //         color: Colors.black.withOpacity(0.3),
            //         blurRadius: 2.0,
            //         offset: const Offset(5.0, 3.0),
            //         spreadRadius: 2.0,
            //       )
            //     ]
            // ),
            child: Center(
              child: Image.asset("assets/fleet_today_logo.jpeg"),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: " Driver",
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}
