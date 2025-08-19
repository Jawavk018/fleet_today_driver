import 'dart:io';
import 'package:driver/edit-profile.dart';
import 'package:driver/portal/change_mobilenumber.dart';
import 'package:driver/portal/change_password.dart';
import 'package:driver/service/commonservice/commonservice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:driver/service/photoService/photoservice.dart';
import '../service/tokenservice/tokenservice.dart';
import '../service/apiservice/apiservice.dart';
import 'color/colors.dart';
import 'cropper/app_helper.dart';
import 'package:intl/intl.dart';

import 'home/home.dart';
import 'home/qrscan.dart';

class Profile extends StatefulWidget {
  const Profile({Key? key}) : super(key: key);

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  TokenService? tokenStorage = TokenService();
  ApiService? apiService = ApiService();
  MediaServices mediaServices = MediaServices();
  CommonService commonService = CommonService();
  dynamic profileImage;
  dynamic logo;
  late var user = {};
  Map<String, dynamic> value = {};
  List drivingEnumList = [];
  List media = [];
  late var driverProfile = [];
  late var mileageDetail = [];
  Map<String, dynamic> profile_image = Map.of({});
  @override
  void initState() {
    user = tokenStorage?.getUser();
    print("user${user}");
    // TODO: implement initState
    super.initState();
    getDriverTypeEnum();
    getProfile();
    // getDriverOrg();

    if (user['orgSno'] != null) {
      getProfile();
    } else {
      if (user['driverSno'] != null) {
        getDriverOrg();
      }
    }
  }

  final driver = FormGroup({
    "logo": FormControl(),
  });

  PickedFile? imageFile;

  Future getImage(int type) async {
    PickedFile? pickedImage = await ImagePicker().getImage(
        source: type == 1 ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 50);
    return pickedImage;
  }

  Future<void> _showChoiceDialog(BuildContext context) {
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text(
              "Choose option",
              style: TextStyle(color: Colors.black),
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  const Divider(
                    height: 1,
                    color: Colors.black,
                  ),
                  ListTile(
                    visualDensity: VisualDensity(horizontal: 0, vertical: -2),
                    onTap: () {
                      _openGallery(context);
                    },
                    title: const Text("Gallery"),
                    leading: const Icon(
                      Icons.account_box,
                      color: Colors.black,
                    ),
                  ),
                  const Divider(
                    height: 1,
                    color: Colors.black,
                  ),
                  ListTile(
                    visualDensity: VisualDensity(horizontal: 0, vertical: -2),
                    onTap: () {
                      _openCamera(context);
                    },
                    title: const Text("Camera"),
                    leading: const Icon(
                      Icons.camera,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          );
        });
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
        title: const Text('Profile', style: TextStyle(color: white),),
      ),
      body: user['driverSno'] != null
          ?
          // Container(
          //   child: user['orgSno'] != null
          //       ?
          Container(
              child: driverProfile.isNotEmpty
                  ? ListView(children: [
                      ReactiveForm(
                          formGroup: driver,
                          child: Column(
                            children: [
                              // Padding(
                              //   padding:
                              //       const EdgeInsets.symmetric(vertical: 30),
                              //   child: Column(
                              //     mainAxisAlignment: MainAxisAlignment.center,
                              //     children: [
                              //       Stack(
                              //         children: [
                              //           GestureDetector(
                              //             onTap: () async {
                              //               setState(() => {});
                              //               // _showChoiceDialog(context);
                              //             },
                              //             child: CircleAvatar(
                              //               backgroundImage: driverProfile[0]
                              //                               ['media'] !=
                              //                           null &&
                              //                       driverProfile[0]['media']
                              //                               ['mediaUrl'] !=
                              //                           null
                              //                   ? NetworkImage(
                              //                       "${driverProfile[0]['media']['mediaUrl']}")
                              //                   : const AssetImage(
                              //                           'assets/profile.png')
                              //                       as ImageProvider,
                              //               radius: 60,
                              //             ),
                              //           ),
                              //           Positioned(
                              //             bottom: 1,
                              //             right: 1,
                              //             child: Container(
                              //               decoration: BoxDecoration(
                              //                   borderRadius: const BorderRadius.all(
                              //                     Radius.circular(
                              //                       50,
                              //                     ),
                              //                   ),
                              //                   color: Colors.white,
                              //                   boxShadow: [
                              //                     BoxShadow(
                              //                       offset: Offset(1, 1),
                              //                       color: Colors.black
                              //                           .withOpacity(
                              //                         0.2,
                              //                       ),
                              //                       blurRadius: 3,
                              //                     ),
                              //                   ]),
                              //               child: Padding(
                              //                   padding:
                              //                       const EdgeInsets.all(2.0),
                              //                   child: Container(
                              //                     height: 35,
                              //                     width: 35,
                              //                     child: IconButton(
                              //                       icon: const Icon(
                              //                         Icons.edit,
                              //                         size: 20,
                              //                       ),
                              //                       onPressed: () {
                              //                         goToAddProfile(context);
                              //                         // Navigator.push(context,MaterialPageRoute(
                              //                         //         builder:(context) =>
                              //                         //             editProfile(
                              //                         //               profile:driverProfile
                              //                         //             )));
                              //                       },
                              //                     ),
                              //                   )
                              //                   // Icon(
                              //                   //     Icons.edit, color: Colors.black
                              //                   // ),
                              //                   ),
                              //             ),
                              //           ),
                              //         ],
                              //       ),
                              //       Padding(
                              //         padding: const EdgeInsets.only(top: 10),
                              //         child: Text(
                              //           "${driverProfile[0]["driverName"]}",
                              //           style: const TextStyle(
                              //               fontSize: 18,
                              //               fontWeight: FontWeight.bold),
                              //         ),
                              //       ),
                              //       GestureDetector(
                              //         onTap: () {
                              //           Navigator.push(
                              //             context,
                              //             MaterialPageRoute(
                              //                 builder: (context) =>
                              //                     ChangePassword()),
                              //           );
                              //         },
                              //         child: const Padding(
                              //           padding:
                              //               EdgeInsets.only(top: 20),
                              //           child: Text(
                              //             "Change Password",
                              //             style: TextStyle(
                              //               color: Colors.orange,
                              //               fontSize: 18,
                              //             ),
                              //           ),
                              //         ),
                              //       ),
                              //       GestureDetector(
                              //         onTap: () {
                              //           Navigator.push(
                              //             context,
                              //             MaterialPageRoute(
                              //                 builder: (context) =>
                              //                     ChangeMobileNumber()),
                              //           );
                              //         },
                              //         child: const Padding(
                              //           padding:
                              //           EdgeInsets.only(top: 20),
                              //           child: Text(
                              //             "Change Mobile Number",
                              //             style: TextStyle(
                              //               color: Colors.orange,
                              //               fontSize: 18,
                              //             ),
                              //           ),
                              //         ),
                              //       )
                              //     ],
                              //   ),
                              // ),
                              // Divider(),

                              Card(
                                color: Colors.white,
                                surfaceTintColor: Colors.transparent,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 10.0, vertical: 6.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    driverProfile[0]["rejectReason"] != null && driverProfile[0]["kycStatus"] == 58
                                        ? SizedBox(
                                      // height: MediaQuery.of(context).size.height*0.15,
                                      child: Column(
                                        children: [
                                          // Padding(
                                          //   padding:
                                          //   EdgeInsets.all(5),
                                          //   child: Text(
                                          //     "Reject Reason :",
                                          //     style: TextStyle(
                                          //       color: Colors.black,
                                          //       fontSize: 18,
                                          //     ),
                                          //   ),
                                          // ),
                                          Padding(
                                            padding:
                                            const EdgeInsets.only(
                                                top: 15.0,
                                                right: 15.0,
                                                left: 15.0),
                                            child: Container(
                                              width: MediaQuery.of(context).size.width*1,
                                              padding: EdgeInsets.all(10),
                                              color: danger,
                                              // width: 400,
                                              child: Text(
                                                // overflow: TextOverflow.ellipsis,
                                                // maxLines: 1,
                                                "${driverProfile[0]["rejectReason"]}",
                                                style: TextStyle(
                                                  color: white,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                        : Container(),
                                    Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Stack(
                                            children: [
                                              GestureDetector(
                                                onTap: () async {
                                                  setState(() => {});
                                                  // _showChoiceDialog(context);
                                                },
                                                child: CircleAvatar(
                                                  backgroundImage: driverProfile[
                                                  0]['media'] !=
                                                      null &&
                                                      driverProfile[0]
                                                      ['media'][
                                                      'mediaUrl'] !=
                                                          null
                                                      ? NetworkImage(
                                                      "${driverProfile[0]['media']['mediaUrl']}")
                                                      : const AssetImage(
                                                      'assets/profile.png')
                                                  as ImageProvider,
                                                  radius: 60,
                                                ),
                                              ),
                                              Positioned(
                                                bottom: 1,
                                                right: 1,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                      const BorderRadius
                                                          .all(
                                                        Radius.circular(
                                                          50,
                                                        ),
                                                      ),
                                                      color: Colors.white,
                                                      boxShadow: [
                                                        BoxShadow(
                                                          offset: Offset(1, 1),
                                                          color: Colors.black
                                                              .withOpacity(
                                                            0.2,
                                                          ),
                                                          blurRadius: 3,
                                                        ),
                                                      ]),
                                                  child: Padding(
                                                      padding:
                                                      const EdgeInsets.all(
                                                          2.0),
                                                      child: Container(
                                                        height: 35,
                                                        width: 35,
                                                        child: IconButton(
                                                          icon: const Icon(
                                                            Icons.edit,
                                                            size: 20,
                                                          ),
                                                          onPressed: () {
                                                            goToAddProfile(
                                                                context);
                                                            // Navigator.push(context,MaterialPageRoute(
                                                            //         builder:(context) =>
                                                            //             editProfile(
                                                            //               profile:driverProfile
                                                            //             )));
                                                          },
                                                        ),
                                                      )
                                                    // Icon(
                                                    //     Icons.edit, color: Colors.black
                                                    // ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Container(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: <Widget>[
                                                // Container(height: 5),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets.only(
                                                      top: 5),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons.person,
                                                        size: 18,
                                                      ),
                                                      Padding(
                                                        padding:
                                                        const EdgeInsets
                                                            .all(5.0),
                                                        child: Text(
                                                          "${driverProfile[0]["driverName"]}",
                                                          style: const TextStyle(
                                                              fontSize: 16,
                                                              fontWeight:
                                                              FontWeight
                                                                  .bold),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets.only(
                                                      top: 5),
                                                  child: Row(
                                                    children: [
                                                      // Icon(Icons.person, size: 18,),
                                                      if (driverProfile[0]["kycStatus"] == 19) ...[
                                                        Padding(
                                                          padding: const EdgeInsets.only(left: 5.0),
                                                          // Icon(Icons.favorite, color: Colors.red, size: 50),
                                                          child: Row(
                                                            children: [
                                                              Icon(Icons.verified, color: Colors.green, size: 14),
                                                              SizedBox(width: 5,),
                                                              Text(
                                                                "Verified",
                                                                style: const TextStyle(
                                                                    fontSize: 14,
                                                                    fontWeight: FontWeight.bold,
                                                                    color: Colors.green),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                      if (driverProfile[0]["kycStatus"] == 20) ...[
                                                        Padding(
                                                          padding: const EdgeInsets.only(left: 5.0),
                                                          // Icon(Icons.favorite, color: Colors.red, size: 50),
                                                          child: Row(
                                                            children: [
                                                              Icon(Icons.info, color: Colors.black45, size: 14),
                                                              SizedBox(width: 5,),
                                                              Text(
                                                                "Not verified",
                                                                style: const TextStyle(
                                                                    fontSize: 14,
                                                                    fontWeight: FontWeight.bold,
                                                                    color: Colors.black45),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                      if (driverProfile[0]["rejectReason"] != null && driverProfile[0]["kycStatus"] == 58) ...[
                                                        Padding(
                                                          padding: const EdgeInsets.only(left: 5.0),
                                                          // Icon(Icons.favorite, color: Colors.red, size: 50),
                                                          child: Row(
                                                            children: [
                                                              Icon(Icons.block, color: Colors.red, size: 14),
                                                              SizedBox(width: 5,),
                                                              Text(
                                                                "Rejected",
                                                                style: const TextStyle(
                                                                    fontSize: 14,
                                                                    fontWeight: FontWeight.bold,
                                                                    color: Colors.red),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                                // Container(height: 5),
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              ChangePassword()),
                                                    );
                                                  },
                                                  child: const Padding(
                                                    padding: EdgeInsets.only(
                                                        top: 10),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.lock,
                                                          size: 14,
                                                        ),
                                                        Padding(
                                                          padding:
                                                          EdgeInsets.all(
                                                              5.0),
                                                          child: Text(
                                                            "Change Password",
                                                            style: TextStyle(
                                                              // color: Colors.orange,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                // Container(height: 10),
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              ChangeMobileNumber()),
                                                    );
                                                  },
                                                  child: const Padding(
                                                    padding: EdgeInsets.only(
                                                        top: 10),
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.phone_android,
                                                          size: 14,
                                                        ),
                                                        Padding(
                                                          padding:
                                                          EdgeInsets.all(
                                                              5.0),
                                                          child: Text(
                                                            "Change Mobile Number",
                                                            style: TextStyle(
                                                              // color: Colors.orange,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Card(
                                      color: Colors.white,
                                      surfaceTintColor: Colors.transparent,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(6.0),
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 6.0),
                                      child: Padding(
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              decoration: const BoxDecoration(
                                                color: Colors.white,
                                              ),
                                              child: Column(
                                                children: [
                                                  driverProfile[0][
                                                              "kmsDrived"] ==
                                                          null
                                                      ? const Text("0",
                                                          style: TextStyle(
                                                              fontSize: 22,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Colors.black))
                                                      : Text(
                                                          "${driverProfile[0]["kmsDrived"]}",
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 20,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .black)),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 15),
                                            const Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 8),
                                              child: Text('Total Driving',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.black)),
                                            ),
                                            Container(
                                                padding:
                                                    const EdgeInsets.all(4),
                                                color: Colors.black,
                                                child: const Text(
                                                  'Kilometer',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      backgroundColor:
                                                          Colors.black),
                                                ))
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Card(
                                      color: Colors.white,
                                      surfaceTintColor: Colors.transparent,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(6.0),
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 6.0),
                                      child: Padding(
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              decoration: const BoxDecoration(
                                                color: Colors.white,
                                              ),
                                              child: Column(
                                                children: [
                                                  driverProfile[0][
                                                              "fuelConsumed"] ==
                                                          null
                                                      ? const Text("0",
                                                          style: TextStyle(
                                                              fontSize: 22,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Colors.black))
                                                      : Text(
                                                          "${driverProfile[0]["fuelConsumed"].round()}",
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 20,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .black)),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 15,
                                            ),
                                            const Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 8),
                                              child: Text('Fuel consumed',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.black)),
                                            ),
                                            Container(
                                                padding:
                                                    const EdgeInsets.all(4),
                                                color: Colors.black,
                                                child: const Text(
                                                  'Litres',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      backgroundColor:
                                                          Colors.black),
                                                ))
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 1,
                                    child: Card(
                                      color: Colors.white,
                                      surfaceTintColor: Colors.transparent,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(6.0),
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 10.0, vertical: 6.0),
                                      child: Padding(
                                        padding: const EdgeInsets.all(15),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                              decoration: const BoxDecoration(
                                                color: Colors.white,
                                              ),
                                              child: Column(
                                                children: [
                                                  driverProfile[0][
                                                              "noOfDaysDrived"] ==
                                                          null
                                                      ? const Text("0",
                                                          style: TextStyle(
                                                              fontSize: 22,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Colors.black))
                                                      : Text(
                                                          "${driverProfile[0]["noOfDaysDrived"]}",
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 20,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .black)),
                                                  // Text('Total',style: TextStyle(fontSize: 12,fontWeight: FontWeight.w500,color:Colors.black))
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 15,
                                            ),
                                            const Padding(
                                              padding:
                                                  EdgeInsets.only(bottom: 8),
                                              child: Text('Total',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color: Colors.black)),
                                            ),
                                            Container(
                                                padding:
                                                    const EdgeInsets.all(4),
                                                color: Colors.black,
                                                child: const Text(
                                                  'Days',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.white,
                                                      fontSize: 14,
                                                      backgroundColor:
                                                          Colors.black),
                                                ))
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(),
                              DefaultTabController(
                                length: 2, // length of tabs
                                initialIndex: 0,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    const TabBar(
                                      labelColor: Colors.black,
                                      indicatorColor: Colors.black,
                                      tabs: [
                                        Tab(
                                            icon: Icon(Icons.person),
                                            text: 'Personal'),
                                        Tab(
                                            icon: Icon(Icons.directions_bus),
                                            text: 'Mileage')
                                      ],
                                    ),
                                    Container(
                                        height: 480, //height of TabBarView
                                        decoration: const BoxDecoration(
                                            border: Border(
                                                top: BorderSide(
                                                    color: Colors.grey,
                                                    width: 0.5))),
                                        child: TabBarView(children: <Widget>[
                                          Column(
                                            children: [
                                              ListTile(
                                                visualDensity: VisualDensity(
                                                    horizontal: 0,
                                                    vertical: -2),
                                                leading: const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 8.0),
                                                  child: Icon(Icons.date_range,
                                                      color: Colors.grey,
                                                      size: 25.0),
                                                ),
                                                title: const Text(
                                                    'Date Of Birth',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.grey)),
                                                subtitle: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Text(
                                                    driverProfile[0]?['dob'] !=
                                                            null
                                                        ? DateFormat(
                                                                'dd-MM-yyyy')
                                                            .format(
                                                                DateTime.parse(
                                                                    driverProfile[
                                                                            0]?[
                                                                        'dob']))
                                                        : "--",
                                                    style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black),
                                                  ),
                                                ),
                                              ),
                                              driverProfile[0]['fatherName'] !=
                                                      null
                                                  ? ListTile(
                                                      visualDensity:
                                                          VisualDensity(
                                                              horizontal: 0,
                                                              vertical: -2),
                                                      leading: const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                top: 8.0),
                                                        child: Icon(
                                                            Icons.person_pin,
                                                            color: Colors.grey,
                                                            size: 25.0),
                                                      ),
                                                      title: const Text(
                                                          'Father Name',
                                                          style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  Colors.grey)),
                                                      subtitle: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(top: 4.0),
                                                        child: Text(
                                                          "${driverProfile[0]["fatherName"]}",
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: Colors
                                                                      .black),
                                                        ),
                                                      ),
                                                    )
                                                  : ListTile(
                                                      visualDensity:
                                                          VisualDensity(
                                                              horizontal: 0,
                                                              vertical: -2),
                                                      leading: const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                                top: 8.0),
                                                        child: Icon(
                                                            Icons.person_pin,
                                                            color: Colors.grey,
                                                            size: 25.0),
                                                      ),
                                                      title: const Text(
                                                          'Father Name',
                                                          style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              color:
                                                                  Colors.grey)),
                                                      subtitle: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(top: 4.0),
                                                        child: Text(
                                                          "-",
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: Colors
                                                                      .black),
                                                        ),
                                                      ),
                                                    ),
                                              ListTile(
                                                visualDensity: VisualDensity(
                                                    horizontal: 0,
                                                    vertical: -2),
                                                leading: const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 8.0),
                                                  child: Icon(
                                                      Icons
                                                          .phone_android_outlined,
                                                      color: Colors.grey,
                                                      size: 25.0),
                                                ),
                                                title: const Text(
                                                    'Mobile Number',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.grey)),
                                                subtitle: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Text(
                                                    "${driverProfile[0]["driverMobileNumber"]}",
                                                    style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black),
                                                  ),
                                                ),
                                              ),
                                              ListTile(
                                                visualDensity: VisualDensity(
                                                    horizontal: 0,
                                                    vertical: -2),
                                                leading: const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 8.0),
                                                  child: Icon(
                                                      Icons.drive_eta_outlined,
                                                      color: Colors.grey,
                                                      size: 25.0),
                                                ),
                                                title: const Text(
                                                    'Licence Number',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.grey)),
                                                subtitle: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Text(
                                                    "${driverProfile[0]["licenceNumber"]}",
                                                    style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black),
                                                  ),
                                                ),
                                              ),
                                              ListTile(
                                                visualDensity: VisualDensity(
                                                    horizontal: 0,
                                                    vertical: -2),
                                                leading: const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 8.0),
                                                  child: Icon(Icons.date_range,
                                                      color: Colors.grey,
                                                      size: 25.0),
                                                ),
                                                title: const Text(
                                                    'Licence Expiry Date',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.grey)),
                                                subtitle: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Text(
                                                    driverProfile[0][
                                                                "licenceExpiryDate"] !=
                                                            null
                                                        ? DateFormat(
                                                                'dd-MM-yyyy')
                                                            .format(DateTime.parse(
                                                                driverProfile[0]
                                                                    [
                                                                    "licenceExpiryDate"]))
                                                        : "--",
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: getDLEColor(
                                                            driverProfile[0][
                                                                "licenceExpiryDate"])),
                                                  ),
                                                ),
                                              ),
                                              ListTile(
                                                visualDensity: VisualDensity(
                                                    horizontal: 0,
                                                    vertical: -2),
                                                leading: const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 8.0),
                                                  child: Icon(Icons.date_range,
                                                      color: Colors.grey,
                                                      size: 25.0),
                                                ),
                                                title: const Text(
                                                    'Transport Licence Expiry Date',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.grey)),
                                                subtitle: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: Text(
                                                    driverProfile.isNotEmpty &&  driverProfile[0][
                                                                "transportlicenceExpiryDate"] !=
                                                            null
                                                        ? DateFormat(
                                                                'dd-MM-yyyy')
                                                            .format(DateTime.parse(
                                                                driverProfile[0]
                                                                    [
                                                                    "transportlicenceExpiryDate"]))
                                                        : "--",
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: driverProfile.isNotEmpty && driverProfile[0]["transportlicenceExpiryDate"] != null ? getTLEColor(
                                                            driverProfile[0][
                                                                "transportlicenceExpiryDate"]) : null),
                                                  ),
                                                ),
                                              ),
                                              ListTile(
                                                visualDensity: VisualDensity(
                                                    horizontal: 0,
                                                    vertical: -2),
                                                leading: const Padding(
                                                  padding:
                                                      EdgeInsets.only(top: 8.0),
                                                  child: Icon(
                                                      Icons.drive_eta_outlined,
                                                      color: Colors.grey,
                                                      size: 25.0),
                                                ),
                                                title: const Text(
                                                    'Driving Licence Type',
                                                    style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.grey)),
                                                subtitle: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                  child: driverProfile[0][
                                                              'drivingLicenceCdVal'] !=
                                                          null
                                                      ? Row(
                                                          children: [
                                                            for (int i = 0;
                                                                i <
                                                                    driverProfile[0]
                                                                            ?[
                                                                            "drivingLicenceCdVal"]
                                                                        ?.length;
                                                                i++)
                                                              Text(
                                                                driverProfile[0]
                                                                            [
                                                                            "drivingLicenceCdVal"]
                                                                        [i] +
                                                                    '  ',
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        16,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w600,
                                                                    color: Colors
                                                                        .black),
                                                              ),
                                                          ],
                                                        )
                                                      : null,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Card(
                                            color: Colors.white,
                                            surfaceTintColor: Colors.transparent,
                                            elevation: 2,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 30),
                                              child: GridView.builder(
                                                  itemCount: driverProfile[0]
                                                          ['mileageDetail']
                                                      .length,
                                                  gridDelegate:
                                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                                    crossAxisCount: 3,
                                                    childAspectRatio:
                                                        (100 / 44),
                                                  ),
                                                  itemBuilder:
                                                      (context, index) {
                                                    return GestureDetector(
                                                      child: SingleChildScrollView(
                                                        child: Column(
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                          .only(
                                                                      bottom: 5),
                                                              child: Text(
                                                                '${driverProfile[0]['mileageDetail'][index]['drivingLicenceType']}',
                                                                style: const TextStyle(
                                                                    color:
                                                                        secondary),
                                                              ),
                                                            ),
                                                            driverProfile[0]['mileageDetail']
                                                                            [
                                                                            index]
                                                                        [
                                                                        'mileage'] !=
                                                                    null
                                                                ? Text(
                                                                    '${driverProfile[0]['mileageDetail'][index]['mileage'].toStringAsFixed(2)}',
                                                                    style: TextStyle(
                                                                        fontSize: 20,
                                                                        color: double.parse(driverProfile[0]['mileageDetail'][index]['mileage'].toString()) < 2
                                                                            ? danger
                                                                            : double.parse(driverProfile[0]['mileageDetail'][index]['mileage'].toString()) < 3
                                                                                ? yellow
                                                                                : success,
                                                                        fontWeight: FontWeight.bold),
                                                                  )
                                                                : const Text(
                                                                    '0',
                                                                    style: TextStyle(
                                                                        fontSize:
                                                                            20,
                                                                        color:
                                                                            danger,
                                                                        fontWeight:
                                                                            FontWeight
                                                                                .bold),
                                                                  )
                                                          ],
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                            ),
                                          ),
                                        ])),
                                  ],
                                ),
                              )
                            ],
                          ))
                    ])
                  : const Center(
                      child: Text("Loading..."),
                    ),
            )
          //     : Column(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   crossAxisAlignment: CrossAxisAlignment.center,
          //   children: [
          //     Image.asset(
          //       "assets/operatornotfound.png",
          //       width: 300,
          //       height: 300,
          //     ),
          //     const Padding(
          //       padding: EdgeInsets.all(8.0),
          //       child: Text(
          //         "Your License not register under any operator, please contact your operator",
          //         textAlign: TextAlign.center,
          //         style: TextStyle(
          //             fontSize: 15, fontWeight: FontWeight.w500),
          //       ),
          //     )
          //   ],
          // ),
          // )
          : Center(
        child: SingleChildScrollView(
          child: Column(
            // mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              const Padding(
                padding:
                EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                child: Text("Are Your Licence Encrypted with QR",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500)),
              ),
              Image.asset(
                "assets/qrscan.jpg",
                width: 130,
                height: 130,
              ),
              const Padding(
                padding:
                EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Text("Scan your license for add your profile!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500)),
              ),
              ElevatedButton(
                onPressed: () {
                  // Navigator.of(context).push(MaterialPageRoute(
                  //   builder: (context) => const QRScan(),
                  // ));

                  scanQR();
                },
                child: Text("Scan License QR",style: TextStyle(color: Colors.black),),
                style:
                ElevatedButton.styleFrom(backgroundColor: yellow),
              ),
              SizedBox(height: 10),
              Text("(OR)"),

              const Padding(
                padding:
                EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Text("Are Your Licence Not Encrypted with QR",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500)),
              ),
              Image.asset(
                "assets/licence.png",
                width: 180,
                height: 180,
              ),
              const Padding(
                padding:
                EdgeInsets.symmetric(horizontal: 30, vertical: 0),
                child: Text("Add your license profile manually",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500)),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const editProfile()),
                  );
                },
                child: Text("Add your profile",style: TextStyle(color: Colors.black),),
                style:
                ElevatedButton.styleFrom(backgroundColor: yellow),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<dynamic> goToAddProfile(BuildContext context) async {
    var value = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => editProfile(profile: driverProfile, type:'editProfile')));
    if (value != null) {
      driverProfile.length = 1;
      print("Value$value");
      setState(() {});
      getProfile();
    }
  }

  getProfile() async {
    Map<String, dynamic> params = {};
    params['driverSno'] = user['driverSno'];
    var result = (await apiService?.get("8055", "/api/get_driver_dtl", params));
    if (result != null && result['data'] != null) {
      List mileageDtlList = [];
      for (int i = 0; i < result['data'][0]['mileageDetail'].length; i++) {
        if (result['data'][0]['mileageDetail'][i]['drivingLicenceType'] !=
                'LMV' &&
            result['data'][0]['mileageDetail'][i]['drivingLicenceType'] !=
                'LMV-TR') {
          mileageDtlList.add(result['data'][0]['mileageDetail'][i]);
        }
      }
      result['data'][0]['mileageDetail'] = mileageDtlList;
      driverProfile = result['data'];
      print('driverProfile$driverProfile');
      setState(() {});
    }
  }

  getDriverOrg() async {
    Map<String, dynamic> params = {};
    params['driverSno'] = user['driverSno'];
    var result =
        (await apiService?.get("8055", "/api/check_driver_org", params));
    print("getDriverOrg$result");
    if (result != null && result['data'] != null) {
      print("getDriverOrg${result['data'].length}");
      if (result['data'].length >= 1) {
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0)),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height *
                      0.1 *
                      result['data'].length,
                  child: ListView(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (int i = 0; i < result['data'].length; i++)
                            ListTile(
                              visualDensity:
                                  VisualDensity(horizontal: 0, vertical: -2),
                              onTap: () {
                                user['orgSno'] = result['data'][i]['orgSno'];
                                tokenStorage?.saveUser(user);
                                Navigator.pop(context);
                                getProfile();
                              },
                              title: Text("${result['data'][i]['orgName']}"),
                              subtitle:
                                  Text("${result['data'][i]['ownerName']}"),
                            )
                        ],
                      ),
                    ],
                  ),
                ),
              );
            });
      } else {}

      setState(() {});
    }
  }

  void _openGallery(BuildContext context) async {
    final pickedFile = await ImagePicker().getImage(
      source: ImageSource.gallery,
    );
    imageFile = pickedFile!;
    if (imageFile != null) {
      var croppedImage = (await AppHelper.cropImage(File(pickedFile.path)));
      if (croppedImage == null) {
        return;
      }
      profileImage = croppedImage.path;
      setState(() {});
      print("bunkImage ${profileImage.runtimeType}");
      var result =
          await mediaServices.cameraFiles(File(profileImage), profileImage);
      media.add(result);
      print("result $result");
    }

    setState(() {});
    print('jawahar');
    print(imageFile.toString());
    Navigator.pop(context);
  }

  void _openCamera(BuildContext context) async {
    final pickedFile = await ImagePicker().getImage(
      source: ImageSource.camera,
    );
    setState(() {
      imageFile = pickedFile!;
    });
    Navigator.pop(context);
  }

  Future<void> scanQR() async {
    String barcodeScanResult;
    try {
      barcodeScanResult = await FlutterBarcodeScanner.scanBarcode(
          '#ff6666', 'Cancel', true, ScanMode.QR);
    } on PlatformException {
      barcodeScanResult = 'Failed to get platform version.';
    }
    var str = barcodeScanResult.split(",");
    value = Map.of({});
    for (int i = 0; i < str.length; i++) {
      value.putIfAbsent('isMultiple', () => false);
      List s = str[i]!.split(":");
      if (s.length != null && s.length == 2) {
        value.putIfAbsent(s[0].trim(), () => s[1].trim());
      } else {
        if (s.length > 0 && s[0].toString().trim().length > 0) {
          List t = str[i - 1]!.split(":");
          value.remove(t[0].trim());
          if (t[0]!.trim()!.toString()!.toLowerCase() == 'cov') {
            value.putIfAbsent(t[0].trim(), () => [t[1].trim(), s[0].trim()]);
          } else {
            value.remove('isMultiple');
            value.putIfAbsent('isMultiple', () => true);
            value.putIfAbsent(t[0].trim(),
                () => {"COV": t[1].trim(), "issueDate": s[0].trim()});
          }
        }
      }
    }
    save();
  }

  save() async {
    Map<String, dynamic> body = {};
    body['driverName'] = value['Name'];
    body['driverMobileNumber'] = user['mobileNumber'];
    // body['kycStatus'] = 20;
    var dob = value['DOB'].toString().split('-');
    body['dob'] = '${dob[2]}-${dob[1]}-${dob[0]}';
    body['licenceNumber'] = value['DLNO'];
    body['appUserSno'] = user['appUserSno'];
    var licExpiryDate =
    (value['Validity'].substring(4, value['Validity'].length)).split('-');
    var licenceExpiryDate =
        '${licExpiryDate[2]}-${licExpiryDate[1]}-${licExpiryDate[0]}';
    body['licenceExpiryDate'] = licenceExpiryDate;
    List licenseTypeList = [];
    for (int i = 1; i <= 15; i++) {
      if (value!['COV$i'] != null) {
        licenseTypeList.add(value['COV$i']['COV'].toString());
      } else {
        break;
      }
    }
    List licenseList = [];
    for (int j = 0; j < licenseTypeList.length; j++) {
      for (int k = 0; k < drivingEnumList.length; k++) {
        if (licenseTypeList[j].trim() == drivingEnumList[k]['cdValue']) {
          licenseList.add(drivingEnumList[k]['codesDtlSno']);
        }
      }
    }
    var data = licenseList.toString().replaceAll('[', '{').replaceAll(']', '}');
    body['drivingLicenceType'] = data;
    print("body$body");
    var result = (await apiService?.post("8053", "/api/create_driver", body));
    print("result$result");
    if (result != null && result['data'] != null) {
      print(result['data']['msg']);
      if (result['data']['msg'] != null) {
        commonService?.presentToast(result['data']['msg']);
      } else {
        user['driverSno'] = result['data']['driverSno'];
        user['driverDtl'] = {"driverName": ""};
        user['driverDtl']["driverName"] = value['Name'];
        print(user);
        tokenStorage?.saveUser(user);
        Navigator.of(context).pop();
        commonService?.presentToast('Driver License Add Successfully');
      }
    }
  }

  getDriverTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'driving_type_cd'};
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    drivingEnumList = result['data'];
    print("drivingEnumListresult$drivingEnumList");
    setState(() {});
  }

  getTLEColor(expiryDate) {
    print("ExpiryDate$expiryDate");
    DateTime currentDate = DateTime.now();
    int count = DateTime.parse(expiryDate).difference(currentDate).inDays;
    if (count > 30) {
      return success;
    } else if (count > 10) {
      return yellow;
    } else {
      return danger;
    }
  }

  getDLEColor(expiryDate) {
    DateTime currentDate = DateTime.now();
    int count = DateTime.parse(expiryDate).difference(currentDate).inDays;
    print("count${count}");
    if (count > 30) {
      print("object");
      return success;
    } else if (count > 10) {
      return yellow;
    } else {
      return danger;
    }
  }
}
