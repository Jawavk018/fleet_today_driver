
import 'package:badges/badges.dart';
import 'package:driver/Job/add_post.dart';
import 'package:driver/Job/job_post.dart';
import 'package:driver/Notification/notification_provider.dart';
import 'package:driver/Share/share.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart' as permissionHandler;
import 'package:provider/provider.dart';
import 'package:driver/Job/job_view.dart';
import 'package:driver/Notification/notification.dart';
import 'package:badges/badges.dart' as badges;
import 'package:driver/color/colors.dart';
import 'package:driver/driver-action/driver-action.dart';
import 'package:driver/scan%20qr/scan-qr.dart';
import 'package:flutter/material.dart';
import 'package:driver/Profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import '../User/user_profile.dart';
import '../portal/splash_screen.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';
import 'package:flip_card/flip_card.dart';
import 'package:intl/intl.dart';


class Home extends StatefulWidget {
  final profile;
  const Home({Key? key, this.profile}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}


class _HomeState extends State<Home> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();

  bool _isInitialized = false;
  int notificationCount = 0;

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  late var user;
  late var profile;
  late var profileList = [];
  late var driverOrg = [];
  late var profileDtl = [];



  bool isLoading = false;
  List notification = [];



  Map<String, dynamic> value = {};
  List drivingEnumList = [];
  List userList = [];
  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      user = tokenStorage?.getUser();
      print("jawahar");
      print("user$user");
      // getNotificationCount();
      _initializeNotifications();
      if (user['driverDtl'] != null) {
        isLoading = false;
      } else {
        isLoading = true;
      }
      profileList.add(widget.profile);
      print("userrrr${widget.profile}");
      if (user['driverSno'] != null) {
        getProfile();
        showDialod();
      }
      if (user['driverSno'] == null) {
        getUserProfile();
      }
      getDriverTypeEnum();
      // getCheckDriverOrg();
    });
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   getNotificationCount();
  // }


  void _initializeNotifications() {
    if (!_isInitialized) {
      _isInitialized = true;
      getNotificationCount();
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primary,
        title: Text(
          "Home",
          style: TextStyle(color: white),
        ),
        // actions: <Widget>[
        //   IconButton(
        //     icon: Icon(
        //       Icons.document_scanner_outlined,
        //       color: Colors.white,
        //     ),
        //     onPressed: () {
        //       scanQR();
        //       // Navigator.of(context).push(MaterialPageRoute(
        //       //   builder: (context) => const QRScan(),
        //       // ));
        //     },
        //   )
        // ],
      ),
      body: ListView(
        children: [
          // Padding(
          //   padding: const EdgeInsets.all(12.0),
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       Row(
          //         mainAxisAlignment: MainAxisAlignment.start,
          //         children: const [
          //           Text("driver Name:",style: TextStyle(
          //             fontSize: 18
          //           )),
          //           Padding(
          //             padding: EdgeInsets.all(8.0),
          //             child: Text("Ram",style: TextStyle(
          //                 fontSize: 20
          //             )),
          //           ),
          //         ],
          //       ),
          //       SizedBox(height: 10,),
          //       Row(
          //         mainAxisAlignment: MainAxisAlignment.start,
          //         children: [
          //           Text("Number:",style: TextStyle(
          //               fontSize: 18
          //           )),
          //           Padding(
          //             padding: const EdgeInsets.all(8.0),
          //             child: Text("Ram",style: TextStyle(
          //                 fontSize: 20
          //             )),
          //           ),
          //         ],
          //       ),
          //     ],
          //   ),
          // ),

          // Image.asset("assets/homeBanner.webp",
          //   fit: BoxFit.cover,
          //
          //   alignment: Alignment.center,),
          Column(
            children: [
              for(int i = 0; i<profileDtl.length; i++)
              FlipCard(
                direction: FlipDirection.HORIZONTAL,
                // front of the card
                front: Container(
                  decoration: BoxDecoration(
                      color: darkAccent,
                      borderRadius: BorderRadius.all(Radius.circular(0.0))),
                  alignment: Alignment.center,
                  height: MediaQuery.of(context).size.height * 0.3,
                  width: MediaQuery.of(context).size.width * 1.0,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    height: 50,
                                    width: 50,
                                    child: CircleAvatar(
                                      backgroundImage:
                                          AssetImage('assets/fleet_today_logo.jpeg'),
                                      radius: 50,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    'DRIVER TODAY',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: white,
                                        fontSize: 18),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child:
                                    profileDtl[0]["licenceNumber"] != null?
                                    Text('DL. NO: ${profileDtl[0]["licenceNumber"]}',
                                        style: TextStyle(
                                            color: white, fontSize: 14,fontWeight: FontWeight.w900)):Text('----', style: TextStyle(color: white),),
                                  )
                                ],
                              ),
                              Container(
                                height: 50,
                                width: 50,
                              ),
                            ]),
                        SizedBox(
                          height: 10,
                        ),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  'assets/download.png',
                                  width: 25,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  'assets/chip1.png',
                                  width: 50,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Column(
                                children: [
                                  Text(
                                    'Date of Birth',
                                    style: TextStyle(
                                        fontSize: 10, color: secondary),
                                  ),
                                  profileDtl[0]["dob"] != null ?
                                  Text(
                                    DateFormat(
                                      'dd-MM-yyyy').format(
                                        DateTime.parse(profileDtl[0]["dob"])),
                                    style:
                                        TextStyle(fontSize: 12, color: white),
                                  ):Text('----', style: TextStyle(color: white),),
                                ],
                              ),
                              profileDtl[
                              0]['media'] !=
                                  null &&
                                  profileDtl[0]
                                  ['media'][
                                  'mediaUrl'] !=
                                      null?
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                    "${profileDtl[0]['media']['mediaUrl']}",
                                  height: 60,
                                  width: 50,
                                  fit: BoxFit.cover,)
                              ):
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  'assets/adam.jpg',
                                  height: 60,
                                  width: 50,
                                  fit: BoxFit.cover,
                                ),
                              )
                            ]),
                        SizedBox(
                          height: 15,
                        ),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    'Name',
                                    style: TextStyle(
                                        fontSize: 10, color: secondary),
                                  ),
                                  profileDtl[0]["driverName"] != null?
                                  Text(
                                    '${profileDtl[0]["driverName"]}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ):Text('----', style: TextStyle(color: white),),
                                ],
                              ),
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Valid Till',
                                        style: TextStyle(
                                            fontSize: 10, color: secondary),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 4.0),
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: secondary),
                                              shape: BoxShape.circle),
                                          child: const Text(
                                            'NT',
                                            style: TextStyle(
                                                fontSize: 10, color: secondary),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  profileDtl[0]["licenceExpiryDate"] != null?
                                  Text(
                                    DateFormat(
                                        'dd-MM-yyyy').format(
                                        DateTime.parse(profileDtl[0]["licenceExpiryDate"])),
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ):Text('----', style: TextStyle(color: white),),
                                ],
                              ),
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Valid Till',
                                        style: TextStyle(
                                            fontSize: 10, color: secondary),
                                      ),
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 4.0),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: secondary),
                                              shape: BoxShape.circle),
                                          child: const Text(
                                            'T',
                                            style: TextStyle(
                                                fontSize: 10, color: secondary),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  profileDtl[0]["transportlicenceExpiryDate"] != null?
                                  Text(
                                    DateFormat(
                                        'dd-MM-yyyy').format(
                                        DateTime.parse(profileDtl[0]["transportlicenceExpiryDate"])),
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ):Text('----', style: TextStyle(color: white),),
                                ],
                              ),
                            ]),
                      ],
                    ),
                  ),
                ),
                // back of the card
                back: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: darkAccent,
                      borderRadius: BorderRadius.all(Radius.circular(0.0))),
                  height: MediaQuery.of(context).size.height * 0.3,
                  width: MediaQuery.of(context).size.width * 1.0,
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        profileDtl[0]["licenceNumber"] != null?
                        Text('${profileDtl[0]["licenceNumber"]}',
                            style: TextStyle(color: white, fontSize: 14)):Text('----', style: TextStyle(color: white),),
                        SizedBox(
                          height: 15,
                        ),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][0]['drivingLicenceType']}',
                                    style: TextStyle(
                                        fontSize: 10, color: secondary),
                                  ),
                                  profileDtl[0]['mileageDetail']
                                  [0]['mileage'] !=
                                      null?
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][0]['mileage'].toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ): const Text(
                                      '0.00',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: white),
                                  )
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][1]['drivingLicenceType']}',
                                    style: TextStyle(
                                        fontSize: 10, color: secondary),
                                  ),profileDtl[0]['mileageDetail']
                                  [1]['mileage'] !=
                                      null?
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][1]['mileage'].toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ): const Text(
                                      '0.00',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: white),
                                  )
                                ],
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  'assets/chip1.png',
                                  width: 50,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ]),
                        SizedBox(
                          height: 10,
                        ),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][2]['drivingLicenceType']}',
                                    style: TextStyle(
                                        fontSize: 10, color: secondary),
                                  ),
                                  profileDtl[0]['mileageDetail']
                                  [2]['mileage'] !=
                                      null?
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][2]['mileage'].toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ): const Text(
                                    '0.00',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: white),
                                  )
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][3]['drivingLicenceType']}',
                                    style: TextStyle(
                                        fontSize: 10, color: secondary),
                                  ),
                                  profileDtl[0]['mileageDetail']
                                  [3]['mileage'] !=
                                      null?
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][3]['mileage'].toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ): const Text(
                                      '0.00',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: white),
                                  )
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][4]['drivingLicenceType']}',
                                    style: TextStyle(
                                        fontSize: 10, color: secondary),
                                  ),
                                  profileDtl[0]['mileageDetail']
                                  [4]['mileage'] !=
                                      null?
                                  Text(
                                    '${profileDtl[0]['mileageDetail'][4]['mileage'].toStringAsFixed(2)}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white),
                                  ): const Text(
                                      '0.00',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: white),
                                  )
                                ],
                              ),
                              // Container(
                              //   // height: 50,
                              //   width: 100,
                              // ),
                            ]),
                        SizedBox(
                          height: 25,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              // mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Address',
                                  style: TextStyle(fontSize: 10, color: secondary),
                                ),
                                profileDtl[0]["address"] != null?
                                Text('${profileDtl[0]["address"]}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white)):
                                Text('----',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white)),
                                profileDtl[0]["currentAddress"] != null?
                                Text('${profileDtl[0]["currentAddress"]}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white)):
                                Text('----',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white)),
                                profileDtl[0]["currentDistrictName"] != null?
                                Text('${profileDtl[0]["currentDistrictName"]}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white)):
                                Text('----',
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: white)),
                              ],
                            ),
                            ClipRRect(
                              // borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/qrimage.png',
                                height: 60,
                                width: 60,
                                fit: BoxFit.cover,
                              ),
                            )

                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
    // Image.asset("assets/homeBanner.webp",
    //   fit: BoxFit.cover,
    //
    //   alignment: Alignment.center,),
          Card(
            color: Colors.white,
              surfaceTintColor: Colors.transparent,
              child: Column(
            children: [
              ListTile(
                title: user['driverDtl'] != null &&
                        user['driverDtl']["driverName"] != null
                    ? Text("${user['driverDtl']["driverName"].toString()}",
                        style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold))
                    :  user['driverDtl'] == null &&
                       userList.isNotEmpty ?  Text('${userList[0]['userName']}') : Text('User'),
                subtitle: userList.isNotEmpty ? Text("${userList[0]["mobileNumber"]}") : Text(""),

                trailing:  user['driverSno'] != null
                    ? user['driverDtl']["rejectReason"] != null ||
                    user['driverDtl']["kycStatus"] != null ? user['driverDtl']["kycStatus"] == '19' ?  Text('Verified',
                  style: TextStyle(fontSize: 16, color: Colors.greenAccent),) : Text('') : Text('') : Text(''),
              ),
            ],
          )),

          SizedBox(
            height: 250,
            child: GridView.count(
              primary: false,
              padding: const EdgeInsets.all(10),
              crossAxisSpacing: 0.5,
              mainAxisSpacing: 0.5,
              childAspectRatio: 1.5,
              crossAxisCount: 3,
              children: <Widget>[
                if (user['driverSno'] != null && user['driverDtl']["kycStatus"] == '19')
                GridTile(
                  child: GestureDetector(
                    onTap: () {
                      // goToScan();
                      getCheckDriverOrg();
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.qr_code_scanner,
                          size: 30,
                        ),
                        Text("Scan to drive")
                      ],
                    ),
                  ),
                ),
                GridTile(
                 child: GestureDetector(
                    onTap: () async {
                      var result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Profile()),
                      );
                      if (result == null) {
                        user = tokenStorage?.getUser();
                        if (user['driverSno'] != null) {
                          getProfile();
                        }
                      }
                    },
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.drive_eta_rounded, size: 30),
                        Text("Register a Driver")
                      ],
                    ),
                  ),
                ),
                if (user['driverSno'] == null) // Check condition here
                  GridTile(
                    child: GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => UserProfile()),
                        );
                      },
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(Icons.perm_identity, size: 30),
                          Text("Profile")
                        ],
                      ),
                    ),
                  ),

                GridTile(
                 child: GestureDetector(
                    onTap: ()  {
                      goToNotification(context);
                    },
                    child: notificationCount == 0 ? Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications),
                        // Image.asset("assets/alarm.png",width: 30,height: 30,),
                        Text("Notification")
                      ],
                    ) : Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        badges.Badge(
                          badgeContent: Text('${notificationCount}',style: TextStyle(color: Colors.white)),
                          shape: BadgeShape.circle,
                          padding: EdgeInsets.all(6),
                          position: BadgePosition.topEnd(top: -10, end: -7),
                          child: Icon(Icons.notifications),
                        ),
                        Text("Notification")
                      ],
                    ),
                  ),
                ),
                GridTile(
                  child: GestureDetector(
                    onTap: () {
                      jobPost(context);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [Icon(Icons.work, size: 30), Text("Find a driver Job")],
                    ),
                  ),
                ),
                GridTile(
                  child: GestureDetector(
                    onTap: () {
                      jobView(context);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [Icon(Icons.personal_video, size: 30), Text("Driver Search")],
                    ),
                  ),
                ),
                Container(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) =>  Share()),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [Icon(Icons.share_outlined, size: 30), Text("Share")],
                    ),
                  )
                ),
                GridTile(
                    child:  GestureDetector(
                      onTap: () {
                        logout();
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [Icon(Icons.logout, size: 30), Text("Logout")],
                      ),
                    )
                ),
              ],
            ),
          ),
          // Image.asset("assets/homeBanner.webp",
          //   fit: BoxFit.cover,
          //
          //   alignment: Alignment.center,),
          user['driverSno'] != null
              ? user['driverDtl']["rejectReason"] != null ||
                      user['driverDtl']["kycStatus"] != null
                  ? Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Card(
                        color: Colors.white,
                        surfaceTintColor: white,
                        elevation: 2,
                        // color: Colors.pink[50],
                        child: Column(
                          children: [
                            if (user['driverDtl']["rejectReason"] != null &&
                                user['driverDtl']["kycStatus"] == '58') ...[
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text('Reject Reason'),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                // child: Text('Your Document Not Clear', style: TextStyle(color: Colors.red),),
                                child: Text(
                                  '${user['driverDtl']["rejectReason"]}',
                                  style: TextStyle(color: Colors.red),
                                ),
                              )
                            ],

                            // if (user['driverDtl']["kycStatus"] == '19') ...[
                            //   Padding(
                            //     padding: const EdgeInsets.all(8.0),
                            //     child: Text(
                            //       'Driver KYC Status',
                            //     ),
                            //   ),
                            //   Padding(
                            //     padding: const EdgeInsets.all(8.0),
                            //     // child: Text('Your Document Not Clear', style: TextStyle(color: Colors.red),),
                            //     child: Text(
                            //       'Your Driver KYC is Verified',
                            //       style: TextStyle(color: Colors.greenAccent),
                            //     ),
                            //   )
                            // ],

                            if (user['driverDtl']["kycStatus"] == '20') ...[
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text('Driver KYC Status'),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                // child: Text('Your Document Not Clear', style: TextStyle(color: Colors.red),),
                                child: Text(
                                  'Your Driver KYC is Not Verified',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              )
                            ]
                          ],
                        ),
                      ))
                  : Container()
              : Container(),
          // Image.asset("assets/homeBanner.webp",
          //   fit: BoxFit.cover,
          //
          //   alignment: Alignment.center,),
        ],
      ),
    );
  }

  logout() {
    tokenStorage?.signOut();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (context) => SplashScreen()));
  }

 Future<void> jobPost(BuildContext context) async{
   var result= await Navigator.push(
     context,
     MaterialPageRoute(builder: (context) => const JobPost()),
   );
   print("result$result");
   if(result==null){
     showDialod();
   }
  }

  Future<void> jobView(BuildContext context) async{
    var result= await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const JobView()),
    );
    print("result$result");
    if(result==null){
      showDialod();
    }
  }


  Future<void> goToNotification(BuildContext context) async{
    var result= await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const Notifications()),
    );
    // getNotificationCount();
    print("result$result");
    if(result==null){
      showDialod();
    }
  }

  // goToScan() async{
  //   setState(() {
  //     user=tokenStorage?.getUser();
  //     print("user$user");
  //
  //   });
  //   if(user['driverInfo']!=null && user['isDriving']!=null){
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(builder: (context) => DriverAction()),
  //     );
  //   }else{
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(builder: (context) => ScanQr()),
  //     );
  //   }
  // }

  // goToScan() async{
  //   setState(() {
  //     user=tokenStorage?.getUser();
  //     print("usersssss$user");
  //
  //   });
  //   if(driverOrg.isEmpty){
  //     print("inside if");
  //     commonService?.presentToast("Your Not Under Any Organization");
  //   }
  //   else if(user['driverInfo']!=null && user['isDriving']!=null){
  //     print("inside else if");
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(builder: (context) => DriverAction()),
  //     );
  //   }
  //   else if(driverOrg != null && driverOrg.length > 1){
  //     print("inside else if length > 1");
  //     showPages(context);
  //   }
  //   else if(driverOrg != null && driverOrg.length == 1){
  //     print("inside else if length = 1");
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(builder: (context) => ScanQr()),
  //     );
  //   }
  //
  // }

  Future<void> showPages(BuildContext context) async {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.4,
          child: Container(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: <Widget>[
                  Text("Select Organization",
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
                  SizedBox(
                    height: 40,
                  ),
                  Expanded(
                    child: ListView.builder(
                        itemCount: driverOrg.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            onTap: () {
                              print("Pressing");
                              user['orgSno'] = driverOrg[index]['orgSno'];
                              user['orgName'] = driverOrg[index]['orgName'];
                              tokenStorage?.saveUser(user);
                              print('USERNEW$user');
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => ScanQr()),
                              );
                            },
                            leading: Icon(Icons.business_outlined),
                            title: Text(
                              "${driverOrg[index]['orgName']}",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          );
                        }),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showNotification(int notificationCount) async {
    if (notificationCount == 0) {
      print('No notifications to show');
      FlutterAppBadger.removeBadge(); // Make sure to remove the badge if there are no notifications
      return;
    }
    print('JAWAHAR $notificationCount');
    permissionHandler.PermissionStatus status = await permissionHandler.Permission.notification.status;
    if (!status.isGranted) {
      print("Notification permission not granted");
      return;
    }

    print('JAWAHAR $notificationCount');

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    const AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'your_channel_id',
      'your_channel_name',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);

    String message = notificationCount == 1
        ? 'You have 1 new message'
        : 'You have $notificationCount new messages';

    await flutterLocalNotificationsPlugin.show(
      0, // Use a unique notification ID
      'New Message',
      message, // Display the correct message based on count
      platformChannelSpecifics,
    );

    if (notificationCount > 0) {
      FlutterAppBadger.updateBadgeCount(notificationCount);
    } else {
      FlutterAppBadger.removeBadge();
    }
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

   getCheckDriverOrg() async {
    if (user['driverSno'] == null) {
      commonService?.presentToast("Please Create your Profile");
    } else {
      if (user['driverDtl']["kycStatus"] != '19') {
        commonService?.presentToast("Your Not Verified by admin");
      } else {
        print(user['isDriving']);
        print("ISDRIVING${user}");
        if(user['isDriving']!=null && user['isDriving']==true){
          print("ISDRIVING${user['isDriving']}");
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DriverAction()),
          );
        }else{
          Map<String, dynamic> params = {};
          params['driverSno'] = user['driverSno'];
          var result =
          (await apiService?.get("8055", "/api/check_driver_org", params));
          if (result != null && result['data'] != null) {
            driverOrg = result['data'];
            if(driverOrg.isEmpty){
              commonService?.presentToast("Your Not under any Organization");
            }else{
              if (driverOrg != null && driverOrg.length > 1) {
                print("inside else if length > 1");
                showPages(context);
              }else if (driverOrg != null && driverOrg.length == 1) {
                print("inside else if length = 1");
                user['orgName'] = driverOrg[0]['orgName'];
                tokenStorage?.saveUser(user);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ScanQr()),
                );
              }
            }
          }
        }
      }
    }
  }

  save() async {
    print('object');
    Map<String, dynamic> body = {};
    body['driverName'] = value['Name'];
    body['driverMobileNumber'] = user['mobileNumber'];
    body['dob'] = value['DOB'];
    body['licenceNumber'] = value['DLNO'];
    var licenceExpiryDate =
        value['Validity'].substring(4, value['Validity'].length);
    body['licenceExpiryDate'] = licenceExpiryDate;
    // body['drivingLicenceType'] = value;
    // for(int i=1; value['COV'].length > 1;i++)
    print("value123${value['COV1']}");
    List licenseTypeList = [];
    for (int i = 1; i <= 15; i++) {
      print("value1234$i${value}");
      if (value!['COV$i'] != null) {
        licenseTypeList.add(value['COV$i']['COV'].toString());
      } else {
        break;
      }
    }
    print("licenseTypeList${licenseTypeList}");
    // print("drivingEnumList${drivingEnumList[0].runtimeType}");
    List licenseList = [];
    for (int j = 0; j < licenseTypeList.length; j++) {
      for (int k = 0; k < drivingEnumList.length; k++) {
        if (licenseTypeList[j].trim() == drivingEnumList[k]['cdValue']) {
          licenseList.add(drivingEnumList[k]['codesDtlSno']);
        }
      }
    }
    var data = licenseList.toString().replaceAll('[', '{').replaceAll(']', '}');
    print('drivinggg${licenseList}');
    body['drivingLicenceType'] = data;
    print('licenseList$licenseList');
    print("body$body");
    var result = (await apiService?.post("8053", "/api/create_driver", body));
    print("result$result");
    if (result != null && result['data'] != null) {
      user['driverSno'] = result['data']['driverSno'];
      tokenStorage?.saveUser(user);
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => Home()),
          (Route route) => false);
      if (result['data']['msg'] != null) {
        commonService?.presentToast('This Driver is Already Exists');
      } else {
        commonService?.presentToast('Driver License Add Successfully');
      }
    }
  }

  getProfile() async {
    print('getProfile');
    Map<String, dynamic> params = {};
    params['driverSno'] = user['driverSno'];
    var result = (await apiService?.get("8055", "/api/get_driver_dtl", params));
    if (result != null && result['data'] != null) {
      print(result['data'][0]);
      profileDtl = result['data'];
      print('PROFILEDETAILS$profileDtl');
      if (user['driverDtl'] == null) {
        user['driverDtl'] = Map.of({
          "driverName": "",
        });
      }
      user["mobileNumber"] = result['data'][0]['driverMobileNumber'].toString();
      user['driverDtl']["driverName"] =
          result['data'][0]['driverName'].toString();
      user['driverDtl']["kycStatus"] =
          result['data'][0]['kycStatus'].toString();
      user['driverDtl']["rejectReason"] =
          result['data'][0]['rejectReason'].toString();
      tokenStorage?.saveUser(user);
      print('USERCHECK$user');
      setState(() {
        // getNotificationCount();
      });
    }
  }


  getNotificationCount() async {
    Map<String, dynamic> params = {};
    params['activeFlag'] = true;
    params['appUserSno'] = user['appUserSno'];
    print('params$params');
    var result = (await apiService?.get("8056", "/api/get_notification_count", params));
    if(result['data']!=null && result['data'].length > 0){
      notificationCount = result['data'][0]['count'];
      print("notificationCount$notificationCount");
    }
    await _showNotification(notificationCount);
  }

  Future<void> showDialod() async {
    print('showDialod');
    Map<String, dynamic> params = {};
    params['driverSno'] = user['driverSno'];
    params['toId'] = user['appUserSno'];
    print('params$params');
    var result = (await apiService?.get("8055", "/api/get_driver_dtl", params));
    print('newProfile$result');
    if (result != null && result['data'] != null) {
      print('result${result['data'][0]}');
      // if(user['driverDtl'] == null){
      //   user['driverDtl'] = Map.of({
      //     "driverName":"",
      //   });
      // }
      // user["mobileNumber"] = result['data'][0]['driverMobileNumber'].toString();
      // user['driverDtl']["driverName"] = result['data'][0]['driverName'].toString();
      // user['driverDtl']["kycStatus"] = result['data'][0]['kycStatus'].toString();
      // user['driverDtl']["rejectReason"] = result['data'][0]['rejectReason'].toString();
      // tokenStorage?.saveUser(user);
      // print('USERCHECK$user');
      if (result['data'] != null &&
          result['data'][0]['notificationDetails'] != null) {
        notification = result['data'][0]['notificationDetails'];
        print('USERCHECK$notification');
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return Dialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0)),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.55,
                  child: ListView(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // for (int i = 0; i < result['data'].length; i++)
                          Padding(
                            padding: EdgeInsets.only(top: 15.0, bottom: 8),
                            child: Text(
                              '${notification[0]["title"]}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 16,
                                  color: success),
                            ),
                          ),
                          // Divider(),
                          Padding(
                            padding: EdgeInsets.only(top: 0.0, bottom: 8),
                            child: Text(
                              '${notification[0]["message"]}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 14,
                                  color: black),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Container(
                            child: Image.asset(
                              "assets/request.jpg",
                              fit: BoxFit.cover,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: success, // foreground
                                    ),
                                    onPressed: () {
                                      setState(() => {});
                                      goToAccept(0,context);
                                    },
                                    child: Text('ACCEPT',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 14)),
                                  )),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text('|',
                                    style: TextStyle(
                                        fontSize: 20, color: Colors.grey)),
                              ),
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: danger, // foreground
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text('DECLINE',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 14)),
                                  ))
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              );

            });
      }
      setState(() {
        // getNotificationCount();
      });
    }
  }

  getDriverTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'driving_type_cd'};
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    drivingEnumList = result['data'];
    print("drivingEnumListresult$drivingEnumList");
    setState(() {});
  }

  getUserProfile() async {
    Map<String, dynamic> params = {'appUserSno': user['appUserSno']};
    var result = (await apiService?.get("8052", "/api/get_app_user_contact", params));
    if(result != null && result['data'] != null){
      userList = result['data'];
      print("userList$userList");
    }
    setState(() {});
  }

  Future<void> goToAccept(index,BuildContext context) async{
    Map<String,dynamic> body={'notificationSno':notification[index]['notificationSno'],
      "toId":notification[index]['fromId'],
      "driverSno":user['driverSno'],"appUserSno":user['appUserSno'],
      "title":"Accepted","acceptStatusCd":122,"message":"${user['driverDtl']['driverName']} accept your request",
      "createdOn":'Asia/Kolkata'};
    print('BODY$body');
    var result=await apiService?.put("8055", "/api/update_driver_accept_status", body);
    // notificationList=result['data'];
    print("resultStatus$result");
    setState(() {
      notification = [];
    });
    Navigator.pop(context,true);

  }
}
