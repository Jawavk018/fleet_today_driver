import 'dart:async';

import 'package:driver/home/home.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../color/colors.dart';
import '../portal/change_password.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';

class AddUserProfile extends StatefulWidget {
  final userView;
  final type;
  const AddUserProfile ({Key? key, this.userView, this.type}) : super(key: key);

  @override
  State<AddUserProfile> createState() => _AddUserProfileState();
}

class _AddUserProfileState extends State<AddUserProfile> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();

  late var user = {};
  late var userView;
  late var userList = [];
  bool isDisabled = true;
  Timer? _debounce;

  @override
  void initState() {
    user = tokenStorage?.getUser();
    print('$user');
    userList.add(widget.userView);
    print('widget.user${widget.userView}');
    print('widget.type${widget.type}');
    super.initState();
    userView = FormGroup({
      "appUserContactSno": FormControl(value: null),
      "userName": FormControl(value: null, validators: [Validators.required]),
      "mobileNumber": FormControl(value: null, validators: [Validators.required]),
      "alternateMobileNumber": FormControl(value: null),
      "email": FormControl(value: null),
    });
    userView.patchValue({
      'mobileNumber' : user['mobileNumber']
    });
    if(widget.userView != null){
      setProfileValue();
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(
          color: white, //change your color here
        ),
        title: widget.userView == null ? Text(
          'Add User Profile',
          style: TextStyle(color: white),
        ) : Text(
          'Update User Profile',
          style: TextStyle(color: white),
        ) ,
      ),
      body: ListView(
        children: [
          ReactiveForm(
              formGroup: userView,
              child: Column(
                children: [
                  SizedBox(height: 20,),
                  Container(
                    margin: const EdgeInsets.all(15.0),
                    child: ReactiveTextField(
                        formControlName: 'userName',
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(8),
                            ),
                          ),
                          prefixIcon: Icon(Icons.person),
                          errorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Colors.red),
                            borderRadius: BorderRadius.all(Radius.zero),
                          ),
                          errorStyle: TextStyle(color: Colors.red),
                          label: Text("Name *"),
                        ),
                        onChanged: onChangeValidate(),
                        validationMessages: {
                          ValidationMessage.required: (error) {
                            return "Name is required";
                          }
                        }
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 15.0,vertical: 10.0),
                    child: ReactiveTextField(
                        readOnly: true,
                        formControlName: 'mobileNumber',
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(
                              Radius.circular(8),
                            ),
                          ),
                          prefixIcon: Icon(Icons.phone_android),
                          errorBorder: OutlineInputBorder(
                            borderSide: const BorderSide(color: Colors.red),
                            borderRadius: BorderRadius.all(Radius.zero),
                          ),
                          errorStyle: TextStyle(color: Colors.red),
                          label: Text("Mobile Number *"),
                        ),
                        onChanged: onChangeValidate(),
                        validationMessages: {
                          ValidationMessage.required: (error) {
                            return "Mobile Number is required";
                          }
                        }
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 15.0,vertical: 10.0),
                    child: ReactiveTextField(
                      keyboardType: TextInputType.number, // Set the keyboard type to number
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly, // Allow only digits
                        LengthLimitingTextInputFormatter(10),   // Limit input to 10 characters
                      ],
                      formControlName: 'alternateMobileNumber',
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(8),
                          ),
                        ),
                        prefixIcon: Icon(Icons.phone_android),
                        errorBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.red),
                          borderRadius: BorderRadius.all(Radius.zero),
                        ),
                        errorStyle: TextStyle(color: Colors.red),
                        label: Text("Alternative Mobile Number"),
                      ),
                      // onChanged: onChangeValidate(),
                      // validationMessages: {
                      //   ValidationMessage.required: (error) {
                      //     return "Mobile Number is required";
                      //   }
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.all(15.0),
                    child: ReactiveTextField(
                      formControlName: 'email',
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(8),
                          ),
                        ),
                        prefixIcon: Icon(Icons.credit_card),
                        errorBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.red),
                          borderRadius: BorderRadius.all(Radius.zero),
                        ),
                        errorStyle: TextStyle(color: Colors.red),
                        label: Text("Email"),
                      ),
                      // onChanged: onChangeValidate(),
                      // validationMessages: {
                      //   ValidationMessage.required: (error) {
                      //     return "Licence Number is required";
                      //   }
                      // },
                    ),
                  ),
                  ElevatedButton(onPressed: (){
                    widget.userView == null ? isDisabled ? null : AddUser() : isDisabled ? null : editUser() ;
                  },
                    child:  widget.userView == null  ? Text('Save', style: TextStyle(color: Colors.white),) : Text('Update', style: TextStyle(color: Colors.white),),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: isDisabled ? Colors.black12 : Colors.black,
                        padding: EdgeInsets.symmetric(horizontal: 35, vertical: 10),
                        textStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                  )
                ],
              )
          )
        ],
      ),
    );
  }

  onChangeValidate() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        isDisabled = userView.invalid;
      });
    });
  }

  Future<void> AddUser() async {
    Map<String, dynamic> body = Map.of(userView.value);
    body['roleCd'] = user['roleCd'];
    body['appUserSno'] = user['appUserSno'];
    print('body${body}');
    var result = await apiService?.post("8052", "/api/insert_app_user_contact", body);
    if (result != null && result['data'] != null) {
      // isLoading = false;
      user['userName'] = userView.value['userName'];
      tokenStorage?.saveUser(user);
      commonService?.presentToast('Add Successfully');
    }
    setState(() {});
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
        Home()), (Route<dynamic> route) => false);
  }

  setProfileValue() {
    userView.patchValue({
      "appUserContactSno": widget.userView[0]?['appUserContactSno'],
      "userName": widget.userView[0]?['userName'] != null ? (widget.userView[0]?['userName'].toString()) : '',
      "mobileNumber": widget.userView[0]?['mobileNumber'] != null ? (widget.userView[0]?['mobileNumber'].toString()):"",
      "alternateMobileNumber": widget.userView[0]?['alternateMobileNumber'] != null ? (widget.userView[0]?['alternateMobileNumber'].toString()):'',
      "email": widget.userView[0]?['email'] != null ? (widget.userView[0]?['email'].toString()):'',
    });
  }

  editUser() async {
    Map<String, dynamic> body = Map.of(userView.value);
    body['roleCd'] = user['roleCd'];
    body['appUserSno'] = user['appUserSno'];
    print('body${body}');
    var result = await apiService?.put("8052", "/api/update_app_user_contact", body);
    if (result != null && result['data'] != null) {
      commonService?.presentToast('Profile updated successfully');
      setState(() {});
    }
    Navigator.pop(context, true);
  }
}
