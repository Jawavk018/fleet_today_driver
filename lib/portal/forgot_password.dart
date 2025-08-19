import 'dart:async';

import 'package:driver/color/colors.dart';
import 'package:flutter/foundation.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../home/home.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

import 'getotp.dart';


class ForgotPassword extends StatefulWidget {
  // const ForgotPassword({Key? key}) : super(key: key);
  final data;
  const ForgotPassword( this.data, {Key? key}) : super(key: key);

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {

  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();
  TokenService? tokenService = TokenService();

  late var appUserList = [];
  bool _passwordVisible = true;
  bool confirmPasswordVisible = true;
  Timer? _debounce;
  bool isLoading = false;
  bool _isDisbled = false;
  var width, height;
  late var user;
  var data;
  bool isOldUser = false;
  bool isLoginFailed = false;
  bool isCallApi = false;
  bool isPassword = true;

  List<dynamic> passwordRules = [
    {"rule": "Length in-between 6 to 15 character"},
    {"rule": "Your New password should match with confirm New password"}
  ];

  final loginForm = FormGroup({
    "appUserSno":  FormControl(),
    "password": FormControl(validators: [
      Validators.required,
      Validators.minLength(6),
      Validators.maxLength(15)
    ]),
    "confirmPassword": FormControl(validators: [
      Validators.required,
      Validators.minLength(6),
      Validators.maxLength(15)
    ]),
  });

  @override
  void initState() {
    super.initState();
    user = tokenService?.getUser();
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
          title: const Text('Forgot Password',style: TextStyle(color: white),),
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
                    'Set your app password here! . Please Change password to access application.',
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
                                padding: EdgeInsets.all(10),
                                child: ReactiveTextField(
                                  onChanged: _on_change_validate(),
                                  obscureText: _passwordVisible,
                                  formControlName: 'password',
                                  keyboardType: TextInputType.visiblePassword,
                                  decoration: InputDecoration(
                                      errorStyle: const TextStyle(color: black),
                                      hintText: "New Password",
                                      fillColor: white,
                                      filled: true,
                                      prefixIcon:  Icon(
                                        _passwordVisible
                                            ? Icons.lock
                                            : Icons.lock_open,
                                        color: black,
                                        size: 20.09,
                                      ),
                                      // labelText: 'Password',
                                      border: OutlineInputBorder(
                                        borderRadius:
                                        BorderRadius.circular(5.0),
                                      ),
                                      suffixIcon: IconButton(
                                          icon: Icon(_passwordVisible
                                              ? Icons.visibility_off
                                              : Icons.visibility),
                                          onPressed: () {
                                            setState(() {
                                              _passwordVisible =
                                              !_passwordVisible;
                                            });
                                          })),
                                  validationMessages: {
                                    ValidationMessage.required: (error) {
                                      return ("Please enter New password");
                                    },
                                    ValidationMessage.minLength: (error) =>
                                    "Password should have minimum 6 characters",
                                    ValidationMessage.maxLength: (error) =>
                                    "Password should have maximum 15 characters"
                                  },
                                )),
                            const SizedBox(height: 5),
                            Padding(
                              padding: EdgeInsets.all(10),
                              child: ReactiveTextField(
                                onChanged: _on_change_validate(),
                                obscureText: confirmPasswordVisible,
                                formControlName: 'confirmPassword',
                                keyboardType: TextInputType.visiblePassword,
                                decoration: InputDecoration(
                                    errorStyle: const TextStyle(color: black),
                                    hintText: "confirm New Password",
                                    fillColor: white,
                                    filled: true,
                                    prefixIcon:  Icon(
                                      confirmPasswordVisible
                                          ? Icons.lock
                                          : Icons.lock_open,
                                      color: black,
                                      size: 20.09,
                                    ),
                                    // labelText: 'Password',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(5.0),
                                    ),
                                    suffixIcon: IconButton(
                                        icon: Icon(confirmPasswordVisible
                                            ? Icons.visibility_off
                                            : Icons.visibility),
                                        onPressed: () {
                                          setState(() {
                                            confirmPasswordVisible =
                                            !confirmPasswordVisible;
                                          });
                                        })),
                                validationMessages: {
                                  ValidationMessage.required: (error) {
                                    return ("Please enter confirm new password ");
                                  },
                                  ValidationMessage.minLength: (error) =>
                                  "Password should have minimum 6 characters",
                                  ValidationMessage.maxLength: (error) =>
                                  "Password should have maximum 15 characters"
                                },
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () {
                                _isDisbled ? goToHome():null;
                                //  getOtp();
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
                                          child:
                                          CircularProgressIndicator(
                                              backgroundColor:
                                              Colors.white,
                                              strokeWidth: 4),
                                          height: 25.0,
                                          width: 25.0,
                                        )
                                            : Container(),
                                        const Text(
                                          "Change Password",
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
                ),
                SizedBox(
                  // height: height,
                  child: ListTile(
                      title: const Text(
                        'Password Rules To be followed',
                        style: TextStyle(
                            color: primary, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                          padding: const EdgeInsets.all(0),
                          child: Column(
                            children: [
                              for (int i = 0; i < passwordRules.length; i++)
                                ListTile(
                                  leading: const Icon(Icons.info),
                                  title: Text(passwordRules[i]['rule']),
                                ),
                            ],
                          ))),
                ),
                SizedBox(
                  height: 20,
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
      if(loginForm.value['password']==loginForm.value['confirmPassword']){
        _isDisbled = loginForm.valid;
      }
      setState(() {

      });
    });
  }

  goToHome() async{
    print('padhu${widget.data}');
    if(widget.data != null){
      print('IF ${widget.data}');
      loginForm.patchValue({
        "appUserSno":widget.data['appUserSno']
      });
      Map<String,dynamic> body=loginForm.value;
      var result = (await apiService?.put("8052", "/api/update_app_user", body));
      if (result != null ) {
        print('isOldUser$result');
        widget.data['isPassword'] = true;
        tokenStorage?.saveUser(widget.data);
        loginForm.reset();
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
            Home()), (Route<dynamic> route) => false);
        commonService?.presentToast('Saved Successfully');
      }
    }
  }

}
