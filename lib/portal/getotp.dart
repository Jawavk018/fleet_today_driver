import 'dart:async';
import 'package:driver/portal/forgot_password.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/firebaseservice/firebaseservice.dart';
import '../service/tokenservice/tokenservice.dart';
import 'package:otp_text_field/otp_field.dart';
import 'package:otp_text_field/style.dart';
import 'package:intl/intl.dart';

import 'change_password.dart';

class GetOtp extends StatefulWidget {
  final data;
  const GetOtp( this.data, {Key? key}) : super(key: key);

  @override
  State<GetOtp> createState() => _GetOtpState();
}

class _GetOtpState extends State<GetOtp> {
  ApiService? apiService = ApiService();
  CommonService? commonService = CommonService();
  TokenService? tokenService = TokenService();
  FirebaseService? firebaseService = FirebaseService();
  Timer? _debounce;
  var deviceId = 0;

  late List appUserList = [];
  late var user;
  OtpFieldController otpbox = OtpFieldController();

  @override
  void initState() {
    super.initState();

    user = tokenService?.getUser();
    setState(() {
    });
    // deviceId = (await PlatformDeviceId.getDeviceId)! as int;
    getAppUserData();
  }


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SingleChildScrollView(
          reverse: true,
          scrollDirection: Axis.vertical,
          child:Column(
            children: [
                    const SizedBox(height: 150),
                    const Image(
                        image: AssetImage(
                            "assets/fleet_today_logo.png"),height:100,),
                    const SizedBox(height: 50),
                    const Text('Driver Today', style: TextStyle(fontSize: 18,color: Colors.black,fontWeight:FontWeight.bold )),
                    const SizedBox(height: 8),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(35),
                        child: Column(
                          children: [
                            const SizedBox(height: 10),
                            OTPTextField(
                              controller: otpbox,
                              length: 6,
                              width: MediaQuery.of(context).size.width,
                              fieldWidth: 50,
                              style: TextStyle(
                                  fontSize: 17
                              ),
                              textFieldAlignment: MainAxisAlignment.spaceAround,
                              fieldStyle: FieldStyle.box,
                              onChanged: (pin) {
                                if(pin.length==6){
                                  verifyOtp(pin);
                                }
                              },
                            ),
                            const SizedBox(height: 30),
                            Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text('New to Driver App ?'),
                                  Text('Contact To 9736273732'),
                                  SizedBox(height: 50),
                                  Text('App Version 1.0'),
                                ],
                              ),
                            ),
                            Padding(
                                padding: EdgeInsets.only(
                                    bottom:
                                        MediaQuery.of(context).viewInsets.bottom))
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  // verifyOtp(value) async {
  //   Map<String,dynamic> body={};
  //   body['deviceId']= "12345";
  //   body['loginTime'] = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
  //   body['timeZone'] = await apiService?.getTimeZone();
  //   body['deviceTypeName'] = 'Android';
  //   body['roleCd'] = 6;
  //   body['mobileNumber'] = widget.data['mobileNumber'];
  //   body['appUserSno'] = widget.data['appUserSno'];
  //   body['simOtp'] = value;
  //   body['pushOtp'] = widget.data['pushOtp'];
  //   body['apiOtp'] = widget.data['apiOtp'];
  //   var result=(await apiService?.post("8052", "/api/verify_otp", body));
  //   print("result$result");
  //   if (result?['isVerifiedUser']) {
  //     if (result['appUserSno'] != null) {
  //       var data = result;
  //       if (result['isVerifiedUser']) {
  //         data.remove('isVerifiedUser');
  //         data['isPassword']=false;
  //         data['mobileNumber']=widget.data['mobileNumber'];
  //         print("data$data");
  //         tokenService?.saveUser(data);
  //         commonService?.presentToast("Login Success");
  //         if ( user==null || !user['isPassword']) {
  //           Navigator.pushReplacement(
  //               context, MaterialPageRoute(builder: (context) =>  ChangePassword()));
  //         }
  //       } else {
  //         commonService?.presentToast("Invalid OTP");
  //       }
  //     } else {
  //       commonService?.presentToast("You are OTP is expired. Please press Resend OTP");
  //
  //     }
  //   } else {
  //     commonService?.presentToast("Invalid OTP");
  //   }
  //   // Navigator.pushNamed(context, '/SignIn');
  //
  // }

  verifyOtp(value) async {
    Map<String, dynamic> body = {};
    body['deviceId'] = "12345";
    body['loginTime'] =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    body['timeZone'] = await apiService?.getTimeZone();
    body['deviceTypeName'] = 'Android';
    body['roleCd'] = 6;
    body['mobileNumber'] = widget.data['mobileNumber'];
    body['appUserSno'] = widget.data['appUserSno'];
    body['simOtp'] = value;
    body['pushOtp'] = widget.data['pushOtp'];
    body['apiOtp'] = widget.data['apiOtp'];
    var result = (await apiService?.post("8052", "/api/verify_otp", body));
    print("result$result");
    if (result?['isVerifiedUser']) {
      if (result['appUserSno'] != null) {
        var data = result;
        if (result['isVerifiedUser']) {
          data.remove('isVerifiedUser');
          data['isPassword'] = false;
          data['mobileNumber'] = widget.data['mobileNumber'];
          print("data$data");
          tokenService?.saveUser(data);
          commonService?.presentToast("Login Success");
          for(int i = 0; i < appUserList.length; i++) {
            if (appUserList[i]['Password'] == null) {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ChangePassword()));
            }
            else {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => ForgotPassword(data)));
            }
          }
        } else {
          commonService?.presentToast("Invalid OTP");
        }
      } else {
        commonService?.presentToast(
            "You are OTP is expired. Please press Resend OTP");
      }
    } else {
      commonService?.presentToast("Invalid OTP");
    }
    Navigator.pushNamed(context, '/SignIn');
  }

  getAppUserData() async {
    Map<String, dynamic> params = {};
    var result = (await apiService?.get("8052", "/api/get_all_app_user", params));
    if (result != null && result['data'] != null) {
      appUserList = result['data'];
      setState(() {});
    }
  }

}
