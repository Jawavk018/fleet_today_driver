import 'dart:async';
import 'package:driver/Profile.dart';
import 'package:driver/color/colors.dart';
import 'package:driver/portal/forgot_password.dart';
import 'package:driver/service/tokenservice/tokenservice.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../home/home.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import 'common/theme_helper.dart';
import 'package:flutter/foundation.dart';
import 'getotp.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();
var user;
  Timer? _debounce;
  bool _isDisbled = false;
  bool isOldUser = false;
  bool isLoading = false;
  bool isLoginFailed = false;
  bool isCallApi = false;
  bool isPassword = true;
bool isOrg=false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  final form = FormGroup({
    "mobileNumber": FormControl(validators: [
      Validators.required,
      Validators.pattern("^((\\+91-?)|0)?[0-9]{10}\$")
    ]),
    "password": FormControl()
  });

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SafeArea(
              child: Container(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                  margin: EdgeInsets.fromLTRB(20, 10, 20, 10),
                  // This will be the login form
                  child: Column(
                    children: [
                      Padding(
                          padding: EdgeInsets.only(top: 100, bottom: 30),
                          child: Image.asset("assets/fleet_today_logo.jpeg", height: 100)),
                      Text(
                        'Signin into your account',
                        style: TextStyle(color: Colors.grey),
                      ),
                      SizedBox(height: 30.0),
                      ReactiveForm(
                          formGroup: form,
                          child: Column(
                            children: [
                              Container(
                                decoration:
                                    ThemeHelper().inputBoxDecorationShaddow(),
                                child: ReactiveTextField(
                                  formControlName: 'mobileNumber',
                                  onChanged: _on_change_validate(),
                                  keyboardType: TextInputType.number,
                                  maxLength: 10,
                                  decoration: InputDecoration(
                                    labelText: "Mobile",
                                    fillColor: Colors.white,
                                    filled: true,
                                    prefixIcon: Icon(Icons.phone_android),
                                    contentPadding:
                                        EdgeInsets.fromLTRB(20, 10, 20, 10),
                                    focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(100.0),
                                        borderSide:
                                            BorderSide(color: Colors.grey)),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(100.0),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade400)),
                                    errorBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(100.0),
                                        borderSide: BorderSide(
                                            color: Colors.red, width: 2.0)),
                                    focusedErrorBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(100.0),
                                        borderSide: BorderSide(
                                            color: Colors.red, width: 2.0)),
                                  ),
                                  validationMessages: {
                                    ValidationMessage.required: (error) {
                                      return ("Please enter your Mobile number ");
                                    },
                                    ValidationMessage.pattern: (error) =>
                                        "Please enter valid Mobile number ",
                                  },
                                ),
                              ),
                              const SizedBox(height: 30.0),
                              isOldUser == true
                                  ? Container(
                                      decoration: ThemeHelper()
                                          .inputBoxDecorationShaddow(),
                                      child: ReactiveTextField(
                                        formControlName: 'password',
                                        onChanged: _on_change_validate(),
                                        obscureText: isPassword,
                                        decoration: InputDecoration(
                                          labelText: "Password",
                                          fillColor: Colors.white,
                                          filled: true,
                                          prefixIcon: Icon(
                                            isPassword
                                                ? Icons.lock
                                                : Icons.lock_open,
                                          ),
                                          suffixIcon: IconButton(
                                              icon: Icon(isPassword
                                                  ? Icons.visibility_off
                                                  : Icons.visibility),
                                              onPressed: () {
                                                setState(() {
                                                  isPassword = !isPassword;
                                                });
                                              }),
                                          contentPadding: const EdgeInsets.fromLTRB(
                                              20, 10, 20, 10),
                                          focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(100.0),
                                              borderSide: BorderSide(
                                                  color: Colors.grey)),
                                          enabledBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(100.0),
                                              borderSide: BorderSide(
                                                  color: Colors.grey.shade400)),
                                          errorBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(100.0),
                                              borderSide: BorderSide(
                                                  color: Colors.red,
                                                  width: 2.0)),
                                          focusedErrorBorder:
                                              OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          100.0),
                                                  borderSide: BorderSide(
                                                      color: Colors.red,
                                                      width: 2.0)),
                                        ),
                                      ),
                                    )
                                  : Container(),
                              SizedBox(height: 15.0),
                              isOldUser == true
                                  ? Container(
                                      margin:
                                          EdgeInsets.fromLTRB(10, 0, 10, 20),
                                      alignment: Alignment.topRight,
                                      child: GestureDetector(
                                        onTap: () {
                                          getOtp();
                                        },
                                        child: const Text(
                                          "Forgot your password?",
                                          style: TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Container(),
                              !isOrg?Container(
                                decoration:
                                    ThemeHelper().buttonBoxDecoration(context),
                                child: ElevatedButton(
                                  style: ButtonStyle(
                                    shape: MaterialStateProperty.all<
                                        RoundedRectangleBorder>(
                                      RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(30.0),
                                      ),
                                    ),
                                    minimumSize:
                                        MaterialStateProperty.all(Size(50, 50)),
                                    backgroundColor: _isDisbled
                                        ? MaterialStateProperty.all(
                                            Colors.black)
                                        : MaterialStateProperty.all(
                                            Colors.grey),
                                    shadowColor: MaterialStateProperty.all(
                                        Colors.transparent),
                                  ),
                                  child: Padding(
                                      padding:
                                          EdgeInsets.fromLTRB(40, 10, 40, 10),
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
                                          Padding(
                                              padding:
                                                  EdgeInsets.only(left: 10),
                                              child: Text(
                                                'Sign In'.toUpperCase(),
                                                style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white),
                                              )),
                                        ],
                                      )),
                                  onPressed: () {
                                    isOldUser && _isDisbled
                                        ? login()
                                        : !isOldUser && _isDisbled
                                            ? getOtp()
                                            : null;
                                    //After successful login we will redirect to profile page. Let's create profile page now
                                  },
                                ),
                              ):Container(),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 30),
                                child: Text("App version 1.0"),
                              )
                            ],
                          )),
                    ],
                  )),
            ),
          ],
        ),
      ),
    );
  }

  _on_change_validate() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _isDisbled = form.valid;
      if (form.value['mobileNumber'].toString().length == 10 && !isCallApi) {
        isCallApi = true;
        goToNumberVerify();
      } else if (form.value['mobileNumber'].toString().length != 10) {
        isOldUser = false;
        isCallApi = false;
      }
      setState(() {});
    });
  }

  goToNumberVerify() async {
    print('NumberVerify');
    Map<String, dynamic> params = {};
    params['mobileNumber'] = form.value['mobileNumber'];
    params['roleCd'] = 6;
    var result = (await apiService?.get(
        "8052", "/api/get_verify_mobile_number", params));
    print('number_result${result['data'][0]}');
    if(result['data'][0]['data']!=null){
      isOldUser = false;
      isOrg=true;
      showBox();
      // _isDisbled = true;
    }else{
      if (result['data'][0]['password'] !=null) {
        isOldUser = true;
        isOrg=false;
        setState(() {

        });
        print('isOldUser$isOldUser');
        print('isPassword$isPassword');
      } else {
        isOldUser = false;
        isOrg=false;
        print('isOldUser$isOldUser');
      }
    }
  }
showBox(){
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Center(child: Image.asset("assets/close.png")),
            content: const Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Text('Failed',textAlign: TextAlign.center,style: TextStyle(
                    fontWeight: FontWeight.w500,fontSize: 20
                ),),
                SizedBox(
                  height: 20,
                ),
                Text("Operator can't be act as a driver.current mobile number register as a operator Try any other number for driver login",textAlign: TextAlign.center,style: TextStyle(
                    fontWeight: FontWeight.w400,fontSize: 16,color: secondary
                ),),
              ],
            ),


          );
        });
}
  login() async {
    String? pushToken;
    var messaging = FirebaseMessaging.instance;
    messaging.getToken().then((value) {
      print("fcmtoken$value");
      pushToken=value;
    });
    Future.delayed(const Duration(seconds: 1),() async {
      isLoading = true;
      isPassword = false;
      setState(() {});
      Map<String, dynamic> body = {};
      body['mobileNumber'] = form.value['mobileNumber'];
      body['password'] = form.value['password'];
      body['pushToken'] =pushToken;
      body['roleCd'] = 6;
      body['timeZone'] = await apiService?.getTimeZone();
      body['deviceTypeName'] = 'Web';
      body['deviceId'] = "12345";
      _isDisbled = true;
      print("body$body");

      var result = (await apiService?.post("8052", "/api/login", body));
      print("result$result");
      isLoading = false;
      _isDisbled = false;
      if (result != null) {
        print("result$result");
        if (result['isVerifiedUser'] == true) {
          result['isPassword'] = true;
          result['mobileNumber'] = form.value['mobileNumber'];
          result['pushToken'] = pushToken;
          if (result['driverSno'] != null) {
            result['driverName'] = result['driverDtl']['driverName'];
            result['drivedKm'] = result['driverDtl']['drivedKm'];
          }
          // tokenStorage?.saveToken(result['accessToken']);
          if (result['driverInfo'] != null &&
              result['driverInfo']['attendanceStatusCd'] == 28) {
            result['isDriving'] = true;
            tokenStorage?.saveUser(result);
          } else {
            tokenStorage?.saveUser(result);
          }
          var muthu = tokenStorage?.getUser();
          print("muthu$muthu");

          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
              Home()), (Route<dynamic> route) => false);

          commonService?.presentToast("Login Successfully");
        } else {
          _isDisbled = false;
          commonService?.presentToast("Check your mobile number and password");
        }
      } else {}
    });

  }

  getOtp() async {
    var pushToken;
    var messaging = FirebaseMessaging.instance;
    messaging.getToken().then((value) {
      print("fcmtoken$value");
      pushToken=value;
    });
    Future.delayed(Duration(seconds: 1),() async {

      Map<String, dynamic> body = {};
      body['mobileNumber'] = form.value['mobileNumber'];
      body['password'] = form.value['password'];
      body['roleCd'] = 6;
      body['deviceId'] = "12345";
      body['pushToken'] = pushToken;
      body['timeZone'] = await apiService?.getTimeZone();
      if (defaultTargetPlatform == TargetPlatform.android) {
        body['deviceTypeName'] = 'Android';
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        body['deviceTypeName'] = 'Ios';
      }
      isLoading = true;
      var result = (await apiService?.post("8052", "/api/signin", body));
      isLoading = false;
      print("result$result");
      if (result['isLogin']) {
        var data = {};
        data['pushOtp'] = result['pushOtp'];
        data['apiOtp'] = result['apiOtp'];
        data['appUserSno'] = result['appUserSno'];
        data['mobileNumber'] = form.value['mobileNumber'];
        isOldUser = true;
        isLoginFailed = false;
        tokenStorage?.signOut();
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => GetOtp(data)));
      } else {
        isLoginFailed = true;
        commonService?.presentToast(result['msg']);
      }
    });

  }
// Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => GetOtp()));

}
