import 'dart:async';
import 'package:driver/home/home.dart';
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

class GetMobileOtp extends StatefulWidget {
  final data;
  const GetMobileOtp( this.data, {Key? key}) : super(key: key);

  @override
  State<GetMobileOtp> createState() => _GetMobileOtpState();
}

class _GetMobileOtpState extends State<GetMobileOtp> {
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
    setState(() { });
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
                        image: AssetImage( 'assets/drive.jpg'),height:100,),
                    const SizedBox(height: 50),
                    const Text('Driver App', style: TextStyle(fontSize: 18,color: Colors.black,fontWeight:FontWeight.bold )),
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
    body['timeZone'] = await apiService?.getTimeZone();
    body['mobileNumber'] = widget.data['mobileNumber'];
    body['appUserSno'] = user['appUserSno'];
    body['simOtp'] = value;
    body['pushOtp'] = widget.data['pushOtp'];
    body['apiOtp'] = widget.data['apiOtp'];
    print(body);
    var result = (await apiService?.put("8052", "/api/tnbus_verify_mobilenumber_change_otp", body));
    print("result$result");
    if(result != null){
      if(result['isUpdated'] != null){
        commonService?.presentToast(result['msg']);
        if(result['isUpdated']){
          user['driverMobileNumber'] = widget.data['mobileNumber'];
          tokenService?.saveUser(user);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Home()));
        }
      }
    }
    // if (result?['isVerifiedUser']) {
    //   if (result['appUserSno'] != null) {
    //     // var data = result;
    //     if (result['isVerifiedUser']) {
    //       // data.remove('isVerifiedUser');
    //       // data['isPassword'] = false;
    //       // data['mobileNumber'] = widget.data['mobileNumber'];
    //       // print("data$data");
    //       // tokenService?.saveUser(data);
    //       commonService?.presentToast("Update Success");
    //     } else {
    //       commonService?.presentToast("Invalid OTP");
    //     }
    //   } else {
    //     commonService?.presentToast(
    //         "You are OTP is expired. Please press Resend OTP");
    //   }
    // } else {
    //   commonService?.presentToast("Invalid OTP");
    // }
    // Navigator.pushNamed(context, '/SignIn');
  }

}
