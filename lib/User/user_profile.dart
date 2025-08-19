import 'dart:async';

import 'package:driver/User/add_user_profile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reactive_forms/reactive_forms.dart';

import '../color/colors.dart';
import '../portal/change_mobilenumber.dart';
import '../portal/change_password.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();

  late var user = {};
  List userList = [];

  @override
  void initState() {
    user = tokenStorage?.getUser();
    print('$user');
    super.initState();
    if (user['driverSno'] == null) {
      getUserProfile();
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
        title: const Text(
          'User Profile',
          style: TextStyle(color: white),
        ),
      ),
      body: ListView(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: userList.length == 0
                    ? ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      minimumSize: Size(0.0, 30.0)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AddUserProfile()),
                    );
                  },
                  icon: Icon(Icons.add, color: white,),
                  label: const Text('Add Post', style: TextStyle(color: white),),
                )
                    : null,
              ),
            ],
          ),

          SizedBox(height: 14,),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    color: Colors.grey.shade200
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.mobile_friendly_rounded),
                      tooltip: 'Increase volume by 10',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  ChangePassword()),
                        );
                        setState(() {
                        });
                      },
                    ),
                    Text('Change Password'),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    color: Colors.grey.shade200
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.mobile_friendly_rounded),
                      tooltip: 'Increase volume by 10',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  ChangeMobileNumber()),
                        );
                        setState(() {
                        });
                      },
                    ),
                    Text('Change MobileNumber'),
                  ],
                ),
              ),
            ],
          ),

          if (userList.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Image.asset(
                "assets/norecord.png",
                width: 300,
                height: 300,
              ),
            )
          else
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Stack(
                  children: [

                    Card(
                      color: Colors.blue.shade50,
                      surfaceTintColor: Colors.transparent,
                      elevation: 0,
                      // color: Colors.black,
                      child: Padding(
                        padding: const EdgeInsets.all(0.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 10,
                            ),
                            ListTile(
                              leading:  Icon(Icons.person),
                              title: Text('${userList[0]['userName']}'),
                            ),
                            ListTile(
                              leading:  Icon(Icons.phone_android),
                              title: Text('${userList[0]['mobileNumber']}'),
                            ),
                            ListTile(
                              leading:  Icon(Icons.phone_android),
                              title: Text('${userList[0]['alternateMobileNumber']}'),
                            ),
                            ListTile(
                              leading:  Icon(Icons.mail),
                              title: Text('${userList[0]['email']}'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 15,
                      right: 13,
                      child: GestureDetector(
                        onTap: () {
                          goToAddProfile(context);
                        },
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              shape: BoxShape.circle,
                            ),
                            padding: EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.edit,
                              color: Colors.blueAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  getUserProfile() async {
    Map<String, dynamic> params = {'appUserSno': user['appUserSno']};
    var result = (await apiService?.get("8052", "/api/get_app_user_contact", params));
    userList = result['data'];
    print("userList$userList");
    setState(() {});
  }

  Future<dynamic> goToAddProfile(BuildContext context) async {
    var value = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => AddUserProfile(userView: userList, type:'addUserProfile')));
    if (value != null) {
      userList.length = 1;
      print("Value$value");
      setState(() {});
      getUserProfile();
    }
  }

}
