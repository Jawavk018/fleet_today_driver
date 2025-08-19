import 'dart:async';

import 'package:driver/Profile.dart';
import 'package:driver/color/colors.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../home/home.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';
import 'getmobileotp.dart';
import 'getotp.dart';

class ChangeMobileNumber extends StatefulWidget {
  const ChangeMobileNumber({Key? key}) : super(key: key);

  @override
  State<ChangeMobileNumber> createState() => _ChangeMobileNumberState();
}

class _ChangeMobileNumberState extends State<ChangeMobileNumber> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();
  Timer? _debounce;
  bool isLoading = false;
   bool _isDisbled = false;
  var width, height;
  late var user;


  final loginForm = FormGroup({
    "appUserSno":  FormControl(),
      "mobileNumber": FormControl(validators: [
      Validators.required,
      Validators.minLength(10),
      Validators.maxLength(10)
    ])
  });

  @override
  void initState() {
    user=tokenStorage?.getUser();
    loginForm.patchValue({
      'appUserSno' : user['appUserSno']
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width;
    height = MediaQuery.of(context).size.height / 2;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: white,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: primary,
          iconTheme: const IconThemeData(
            color: white, //change your color here
          ),
          title: const Text('Change Mobile Number', style: TextStyle(color:white),),
        ),
        body: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: ReactiveForm(
            formGroup: loginForm,
            child: Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                const SizedBox(
                  height: 100,
                  width: 100,
                  child: Image(image: AssetImage('assets/fleet_today_logo.jpeg')),
                ),
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    'Change your app Mobile Number here!',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(color: primary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Card(
                    elevation: 2,
                    color: Colors.white,
                    surfaceTintColor: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: SizedBox(
                        // height: 300,
                        width: width,
                        child: Column(
                          children: [
                            Padding(
                                padding: const EdgeInsets.all(10),
                                child: ReactiveTextField(
                                  onChanged: _on_change_validate(),
                                  formControlName: 'mobileNumber',
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                      errorStyle: const TextStyle(color: black),
                                      hintText: "MobileNumber",
                                      fillColor: white,
                                      filled: true,
                                      prefixIcon:  const Icon(Icons.phone_android,
                                        color: black,
                                        size: 20.09,
                                      ),
                                      // labelText: 'Password',
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(5.0),
                                      )),
                                  validationMessages: {
                                    ValidationMessage.maxLength: (error) =>
                                        "Password should have maximum 10 characters"
                                  },
                                )),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () {
                                print("onTap $_isDisbled");
                                _isDisbled ? verifyMobileNumber():null;
                              },
                              child: Container(
                                width: 300,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: _isDisbled ? yellow : secondary),
                                child: Padding(
                                    padding: const EdgeInsets.all(15.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        isLoading
                                            ? const SizedBox(
                                                height: 25.0,
                                                width: 25.0,
                                                child:
                                                    CircularProgressIndicator(
                                                        backgroundColor:
                                                            Colors.white,
                                                        strokeWidth: 4),
                                              )
                                            : Container(),
                                        const Text(
                                          "Get OTP",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: white),
                                        )
                                      ],
                                    )),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  _on_change_validate() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _isDisbled = loginForm.valid;
      setState(() { });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  verifyMobileNumber() async{
    var pushToken;
    var messaging = FirebaseMessaging.instance;
    messaging.getToken().then((value) {
      print("fcmtoken$value");
      pushToken=value;
    });Future.delayed(Duration(seconds: 1),() async {
      Map<String, dynamic> body = {};
      body = Map.of(loginForm.value);
      body['deviceId'] = "12345";
      body['pushToken'] = pushToken;
      body['timeZone'] = await apiService?.getTimeZone();
      print(body);
      var result = await apiService?.put("8052", "/api/get_mobile_verification", body);
      if (result != null && result['data'] != null) {
        if(result['data']['msg'] != null) {
          commonService?.presentToast(result['data']['msg']);
        } else {
          var data = {};
          data['pushOtp'] = result['data']['pushOtp'];
          data['apiOtp'] = result['data']['apiOtp'];
          data['mobileNumber'] = body['mobileNumber'];
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => GetMobileOtp(data)));
        }
      }else{
      }
    });

  }
}
