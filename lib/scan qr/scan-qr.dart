import 'dart:async';
import 'package:driver/driver-action/driver-action.dart';
import 'package:driver/scan%20qr/searchVehicle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:adaptive_action_sheet/adaptive_action_sheet.dart';

import '../color/colors.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';

class ScanQr extends StatefulWidget {
  const ScanQr({Key? key}) : super(key: key);

  @override
  State<ScanQr> createState() => _ScanQrState();
}

class _ScanQrState extends State<ScanQr> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();
  var selectedVehicle = {};
  late var user;
  late List vehicleList = [
    // {"vehicleNumber":"TN67AZ0001"},
    // {"vehicleNumber":"TN67AZ0002"},
    // {"vehicleNumber":"TN67AZ0003"},
    // {"vehicleNumber":"TN67AZ0004"},
    // {"vehicleNumber":"TN67AZ0005"},
  ];

  bool _isDisbled = false;
  Timer? _debounce;
  TextEditingController vehicle = TextEditingController();
  List<dynamic>? newDataList;
  int? sourceVehicleSno;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    user = tokenStorage?.getUser();
    print("user$user");
    if (user['orgSno'] != null) {
      getVehicle();
    }else{
      if(user['driverSno']!=null){
        getDriverOrg();
      }
    }

  }

  void dispose() {
    vehicle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text(
            'QR Scan',
            style: TextStyle(color: Colors.white),
          )),
      body: Builder(builder: (BuildContext context) {
        return
          // user['orgSno'] != null ?
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text('${user['orgName']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: Colors.orange), ),
              Container(
                  alignment: Alignment.center,
                  child: Flex(
                      direction: Axis.vertical,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        GestureDetector(
                          onTap: () => scanQR(),
                          child: const Image(
                            image: AssetImage('assets/qrscan.jpg'),
                            height: 100,
                          ),
                        ),
                        const Text('Scan Here',
                            style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 40),
                        const Text('OR',
                            style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 60),
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: TextField(
                            controller: vehicle,
                            onTap: () {
                              getSearchList();
                            },
                            autofocus: false,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                              hintText: 'Search Vehicle Here...',
                            ),
                            onChanged: _on_change_validate(),
                          ),
                        ),
                      ])),
            ],
          );
        // : Column(
        //     mainAxisAlignment: MainAxisAlignment.center,
        //     crossAxisAlignment: CrossAxisAlignment.center,
        //     children: [
        //       Image.asset("assets/operatornotfound.png",width: 300,height: 300,),
        //       const Padding(
        //         padding: EdgeInsets.all(8.0),
        //         child: Text(
        //           "Your License not register under any operator, please contact your operator",
        //           textAlign: TextAlign.center,
        //           style: TextStyle(
        //             fontSize: 15,fontWeight: FontWeight.w500
        //           ),
        //         ),
        //       )
        //     ],
        //   );
      }),
      bottomNavigationBar: user['orgSno'] != null
          ? Material(
              color: _isDisbled ? yellow : secondary,
              child: InkWell(
                onTap: () {
                  vehicle.text.isNotEmpty ? goToContinue() : null;
                },
                child: const SizedBox(
                  height: kToolbarHeight,
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      'CONTINUE',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            )
          : Container(
              child: Text(""),
            ),
    );
  }

  getSearchList() async {
    var result = await Navigator.push(
        context, MaterialPageRoute(builder: (context) => SearchVehicle()));
    if (result != null) {
      vehicle.text = result['vehicleRegNumber'];
      sourceVehicleSno = result['vehicleSno'];
      print('result $result');
    }
    selectedVehicle = result;
    setState(() {});
  }

  Future<void> scanQR() async {
    String barcodeScanResult;
    try {
      barcodeScanResult = await FlutterBarcodeScanner.scanBarcode(
          '#ff6666', 'Cancel', true, ScanMode.QR);
    } on PlatformException {
      barcodeScanResult = 'Failed to get platform version.';
    }

    print("%%%%%$barcodeScanResult");
    print("%%%%%vehicleList $vehicleList");

    for (int i = 0; i < vehicleList.length; i++) {
      if (vehicleList[i]['vehicleRegNumber'] == barcodeScanResult) {
        selectedVehicle = vehicleList[i];
        print('vehicleeee${selectedVehicle}');
      }
    }
    user['driverInfo']=selectedVehicle;
    tokenStorage?.saveUser(user);
    print('user$user');
    vehicle.text = selectedVehicle['vehicleRegNumber'];
    setState(() {});
  }

  _on_change_validate() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _isDisbled = vehicle.text.isNotEmpty;
      });
    });
  }

  // goToContinue() async {
  //   print('object');
  //   print(selectedVehicle);
  //   user['driverInfo'] = selectedVehicle;
  //   user['vehicleRegNumber'] =
  //       selectedVehicle['driverInfo']['vehicleRegNumber'];
  //   user['driverName'] = selectedVehicle['driverInfo']['driverName'];
  //   user['drivedKm'] = selectedVehicle['driverInfo']['drivedKm'];
  //
  //   print("user$user");
  //   tokenStorage?.saveUser(user);
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(builder: (context) => DriverAction()),
  //   );
  // }

  goToContinue() async {
    print('object');
    print("SELECT$selectedVehicle");
    user['driverInfo'] = selectedVehicle;
    user['vehicleRegNumber'] =
    selectedVehicle['driverInfo']['vehicleRegNumber'];
    user['driverName'] = selectedVehicle['driverInfo']['driverName'];
    user['drivedKm'] = selectedVehicle['driverInfo']['drivedKm'];
    user['fuelTankCapacity'] = selectedVehicle['fuelTankCapacity'];
    tokenStorage?.saveUser(user);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DriverAction()),
    );
  }


  getVehicle() async {
    var user=tokenStorage?.getUser();
    Map<String, dynamic> params = {};
    params['orgSno'] = user['orgSno'];
    params['driverSno'] = user['driverSno'];
    params['roleCd'] = 6;
    params['vehicleType']='all';
print("params$params");
    var result =
        (await apiService?.get("8053", "/api/get_org_vehicle", params));
    // print("result$result");
    if (result != null && result['data'] != null) {
      vehicleList = result['data'];
      print("vehicleList$vehicleList");
    }
    newDataList = List.from(vehicleList);
    print(newDataList);
    setState(() {});
  }

  getDriverOrg() async{
    Map<String, dynamic> params = {};
    params['driverSno'] = user['driverSno'];
    var result = (await apiService?.get("8055", "/api/check_driver_org", params));
    if (result != null && result['data'] != null) {
      if(result['data'].length>=1){
        for(int i=0;i<result['data'].length;i++)
          // showDialog(context: context, builder: (BuildContext context){
          //   return Dialog(
          //     shape: RoundedRectangleBorder(
          //         borderRadius:BorderRadius.circular(10.0)),
          //     child: SizedBox(
          //       height: MediaQuery.of(context).size.height*0.1*result['data'].length,
          //       child: ListView(
          //         children: [
          //           Column(
          //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //             children: [
          //               for(int i=0;i<result['data'].length;i++)
          //                 ListTile(
          //                   onTap: (){
          //                     user['orgSno']=result['data'][i]['orgSno'];
          //                     tokenStorage?.saveUser(user);
          //                     getVehicle();
          //                     Navigator.pop(context);
          //                     // getDriverOrg();
          //                   },
          //                   title: Text("${result['data'][i]['orgName']}"),
          //                   subtitle: Text("${result['data'][i]['ownerName']}"),
          //                 )
          //             ],
          //           ),
          //         ],
          //       ),
          //     ),
          //   ) ;
          // }
          // );
          user['orgSno']=result['data'][i]['orgSno'];
        tokenStorage?.saveUser(user);
        getVehicle();
      }
      else{
      }

    }
  }
}
