import 'package:badges/badges.dart' as badges;
import 'package:driver/color/colors.dart';
import 'package:driver/cropper/app_helper.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import '../home/home.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/photoService/photoservice.dart';
import '../service/tokenservice/tokenservice.dart';

class Attendance extends StatefulWidget {
  const Attendance({Key? key}) : super(key: key);

  @override
  State<Attendance> createState() => _AttendanceState();
}

class _AttendanceState extends State<Attendance> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();
  MediaServices mediaServices = MediaServices();
  late List media = [];
  String? currentOdoMeterValue ;
  bool isLoading = false;
  bool isDisable=false;
  // late dynamic startImagePath;
  final vehicleNumber = TextEditingController();
  final endValue = TextEditingController();

//   final startOdoValue = TextEditingController();
  late var user = {};
  dynamic attendanceImage;

  @override
  void initState() {
    endValue.addListener(_printLatestValue);
    user = tokenStorage?.getUser();
    print("object$user");
    if(user['driverInfo']!=null){
      vehicleNumber.text = user['driverInfo']['vehicleRegNumber'];
      checkOdoMeterReading();
      getVehicleInfo();

    }

    super.initState();
  }

  final form = FormGroup({
    "vehicleSno": FormControl(validators: [Validators.required]),
    "startValue": FormControl(validators: [Validators.required])
  });

  @override
  void dispose() {
    endValue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primary,
        iconTheme: const IconThemeData(
          color: white, //change your color here
        ),
        title: Text("Attendance",style: TextStyle(color: white),),
      ),
      body: user['driverInfo']?['driverAttendanceSno'] == null ? ReactiveForm(
        formGroup: form,
        child: ListView(
          children: [
            GestureDetector(
                onTap: () {
                  _openCamera(context);
                },
                child: media.isEmpty
                    ? Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                        padding: EdgeInsets.only(top: 50),
                        child: Image.asset(
                          "assets/picture.png",
                          height: 100,
                          width: 100,
                        )),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 30),
                      child: Text("Odometer  Reading"),
                    )
                  ],
                )
                    :  Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Container(
                    width: 120,
                    height: 140,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      // border: Border.all(color: Colors.black12, width: 1),
                        borderRadius: const BorderRadius.all(Radius.circular(10)),
                        // color: Colors.grey,
                        image: DecorationImage(
                          image:FileImage(File(attendanceImage)!),
                          // fit: BoxFit.cover,
                        )),
                  ),
                )
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: TextField(
                      readOnly: true,
                      controller: vehicleNumber,
                      decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Vehicle Number',
                          prefixIcon: Icon(Icons.bus_alert_outlined)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: ReactiveTextField(
                      formControlName: "startValue",
                      decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: 'Odometer Reading',
                          prefixIcon: Icon(Icons.electric_meter_outlined)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 30, right: 16, left: 16),
              child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    minimumSize: const Size.fromHeight(50), // NEW
                  ),
                  onPressed: () {
                    goToStartDrive();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      isLoading
                          ? const SizedBox(
                        height: 25.0,
                        width: 25.0,
                        child: CircularProgressIndicator(
                            backgroundColor: white,
                            strokeWidth: 4),
                      )
                          : Container(),
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text("Start Driving",
                            style: TextStyle(fontSize: 16)),
                      ),
                    ],
                  )),
            )
          ],
        ),
      ):ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.bus_alert),
            title: Text('Bus Name', style: TextStyle(fontSize: 18)),
            trailing: badges.Badge(
              toAnimate: false,
              shape: badges.BadgeShape.square,
              badgeColor: primary,
              borderRadius: BorderRadius.circular(5),
              badgeContent: Text('${user['driverInfo']['vehicleName']}', style: TextStyle(color: white)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 70),
            child: Divider(
                thickness: 1

            ),
          ),

          ListTile(
            leading: Icon(Icons.military_tech_outlined),
            title: Text('Bus Number', style: TextStyle(fontSize: 18)),
            trailing: badges.Badge(
              toAnimate: false,
              shape: badges.BadgeShape.square,
              badgeColor: primary,
              borderRadius: BorderRadius.circular(5),
              badgeContent: Text('${user['driverInfo']['vehicleRegNumber']}', style: TextStyle(color: white)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 70),
            child: Divider(
                thickness: 1

            ),
          ),

          ListTile(
            leading: const Icon(Icons.watch_later_outlined),
            title: const Text('Driving Start Time', style: TextStyle(fontSize: 18)),
            trailing: badges.Badge(
              toAnimate: false,
              shape: badges.BadgeShape.square,
              badgeColor: primary,
              borderRadius: BorderRadius.circular(5),
              badgeContent: Text('${DateFormat('dd-MM-yyyy HH:mm a').format(DateTime.parse(user['driverInfo']['startTime']))}', style: TextStyle(color: white)),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 70),
            child: Divider(
                thickness: 1

            ),
          ),

          ListTile(
            leading: Icon(Icons.speed),
            title: Text('Odo Meter', style: TextStyle(fontSize: 18)),
            trailing: badges.Badge(
              toAnimate: false,
              shape: badges.BadgeShape.square,
              badgeColor: primary,
              borderRadius: BorderRadius.circular(5),
              badgeContent: Text('${user['driverInfo']['startValue']}', style: TextStyle(color: white)),
            ),
          ),

          media.isEmpty ? GestureDetector(
            onTap: (){_openCamera(context);},
            child: SizedBox(
                height: 200,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Image.asset("assets/picture.png"),
                    ),
                    Padding(padding: EdgeInsets.all(10),
                      child: Text('Take odometer reading', style: TextStyle(fontSize: 16),),)
                  ],
                )),
          ): Padding(
            padding: const EdgeInsets.all(14.0),
            child: Container(
              width: 120.0,
              height: 140.0,
              padding: EdgeInsets.symmetric(vertical: 50),
              decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  // border: Border.all(color: Colors.black12, width: 1),
                  // color: Colors.grey,
                  image: DecorationImage(
                    image:FileImage(File(attendanceImage)!),
                    // fit: BoxFit.cover,
                  )),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              keyboardType: TextInputType.number,
              controller: endValue,
              decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Odo meter reading',
                  prefixIcon: Icon(Icons.bus_alert_outlined)),
            ),
          ),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(top:5, left: 20),
                child: Text('Current odometer value is $currentOdoMeterValue', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.only(top: 30),
            child: SizedBox(height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor:isDisable ? yellow :secondary),
                onPressed: () {
                  isDisable ? goToEndDriving() : null;
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    isLoading
                        ? const SizedBox(
                      height: 25.0,
                      width: 25.0,
                      child: CircularProgressIndicator(
                          backgroundColor: white,
                          strokeWidth: 4),
                    )
                        : Container(),
                    const Padding(
                      padding: EdgeInsets.all(10),
                      child: Text("End Driving",
                          style: TextStyle(fontSize: 16, color: white)),
                    ),
                  ],
                ),
              ),
            ),
          )          //   margin: EdgeInsets.all(25),

        ],
      ),
    );
  }

  void _openCamera(BuildContext context) async {
    final pickedFile = await ImagePicker().getImage(
        source: ImageSource.camera,imageQuality: 25
    );
    if (pickedFile != null) {
      var  _croppedImage = (await AppHelper.cropImage(File(pickedFile.path))) ;
      if (_croppedImage == null) {
        return;
      }
      attendanceImage = _croppedImage.path;
      setState(() {});
      print("bunkImage ${attendanceImage.runtimeType}");
      var result = await mediaServices.cameraFiles(
          File(attendanceImage), attendanceImage);
      media.add(result);
      print("result $result");
    }

    // var result = await mediaServices.cameraFiles(
    //     File(pickedFile!.path), pickedFile!.path);
    // media.add(result);
    // print("startImage$result");
    // setState(() {});
    // print("startImagePath${startImagePath.path}");
    // Navigator.pop(context);
  }

  getVehicleInfo() async {
    Map<String, dynamic> params = {};
    params['vehicleRegNumber'] = user['driverInfo']['vehicleRegNumber'];
    params['activeFlag'] = true;
    var result = (await apiService?.get(
        "8053", "/api/get_barcode_vehicles_dtl", params));
    form.patchValue({
      "vehicleSno": result['data']?['vehicleSno'],
    });
    print("result$result");
  }

  checkOdoMeterReading() async {
    Map<String, dynamic> params = {};
    params['vehicleSno'] = user['driverInfo']['vehicleSno'];
    var result =
    (await apiService?.get("8055", "/api/check_odometer_reading", params));
    print("checkOdoMeterReading $result");
    if (result['data'][0]['currentOdoMeterValue'] != null) {
      currentOdoMeterValue = result['data'][0]['currentOdoMeterValue'].toString();
      print(result);
      form.patchValue({
        "startValue": currentOdoMeterValue,
      });
      setState(() {});
    }else{
      currentOdoMeterValue='0.0';
      setState(() {

      });
    }

    // print("result$result");
  }

  goToStartDrive() async {
    // checkOdoMeterReading();
    isLoading = true;
    setState(() {
    });
    Map<String, dynamic> body = {};
    body['vehicleSno'] = form.value['vehicleSno'];
    body['startValue'] = form.value['startValue'];
    body['media'] = media;
    body['driverSno'] = user['driverSno'];
    body['attendanceStatusCd'] = 28;
    body['acceptStatus'] = false;
    body['startTime'] =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    print('Body${form.value}');
    if(double.parse(currentOdoMeterValue!)<=double.parse(body['startValue'])) {
      var result =
      (await apiService?.post("8053", "/api/insert_driver_attendance", body));
      if (result != null && result['data'] != null) {
        isLoading = false;
        setState(() {});
        if (result['data']['msg'] != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("${result['data']['msg']}"),
          ));
          // CommonService?.presentToast(result?.data?.msg);
        } else {
          var driverInfo = {
            "driverAttendanceSno": result['data']['driverAttendanceSno'],
            "vehicleName": user['driverInfo']['vehicleName'],
            "vehicleSno": user['driverInfo']['vehicleSno'],
            "vehicleRegNumber": user['driverInfo']['vehicleRegNumber'],
            "startTime": body['startTime'],
            "startValue": form.value['startValue']
          };
          user['driverInfo'] = driverInfo;
          user['isDriving'] = true;
          user['isPassword'] = true;
          tokenStorage?.saveUser(user);
          commonService?.presentToast('Driving Started Successfully');
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
              Home()), (Route<dynamic> route) => false);

        }
      }
    }else{
      commonService?.presentToast('Please check odometer reading');
    }
  }
  void _printLatestValue() {
    if(endValue.text.isNotEmpty){
      isDisable=true;
    }else{
      isDisable=false;
    }
    setState(() {});
  }

  goToEndDriving() async{
    isLoading = true;
    isDisable=true;
    setState(() {
    });
    Map<String, dynamic> body = {};
    body['driverAttendanceSno']=user['driverInfo']['driverAttendanceSno'];
    body['endValue']=endValue.text;
    body['media']=media;
    body['vehicleSno']=user['driverInfo']['vehicleSno'] ;
    body['driverSno']=user['driverSno'];
    body['reportId']=user['reportId'];
    body['endTime']=DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    print(body);
    if(double.parse(currentOdoMeterValue!)<=double.parse(body['endValue'])){
      var result =
      (await apiService?.put("8053", "/api/update_driver_attendance", body));
      print("result$result");
      if(result!=null && result['data']!=null){
        if(result['data']['msg']!=null){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text("${result['data']['msg']}")));
        }else{
          // var appUser = {};
          // appUser['appUserSno'] = user['appUserSno'];
          // appUser['driverSno'] = user['driverSno'];
          // appUser['orgSno'] = user['orgSno'];
          // appUser['roleCd'] = user['roleCd'];
          // appUser['roleCdValue'] = user['roleCdValue'];
          // appUser['siginConfigSno'] = user['siginConfigSno'];
          // tokenStorage?.removeStorage();
          commonService?.presentToast('Driving Ended Successfully');
          user['isDriving'] = false;
          user['isPassword'] = true;
          user['reportId']=null;
          user.remove('driverInfo');
          tokenStorage?.saveUser(user);
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
              Home()), (Route<dynamic> route) => false);
        }
      }
    }else{
      commonService?.presentToast('Please check odometer reading');
      isLoading = false;
      setState(() {
      });
    }
  }
}