import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:driver/service/apiservice/apiservice.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';
import 'home.dart';
import 'package:intl/intl.dart';

class QRScan extends StatefulWidget {
  const QRScan({Key? key}) : super(key: key);

  @override
  State<QRScan> createState() => _QRScanState();
}

class _QRScanState extends State<QRScan> {
  ApiService apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();


  dynamic result;
  late var user;
  Map<String, dynamic> value = {};
  List drivingEnumList = [];
  QRViewController? controller;
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setState(() {
      user=tokenStorage?.getUser();
      print('user$user');
    });
    getDriverTypeEnum();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          Expanded(flex: 4, child: _buildQrView(context)),
        ],
      ),
    );
  }

  Widget _buildQrView(BuildContext context) {
    print(value);
    print('Nameeeeee${value['Name']}');
    var scanArea = (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? 150.0
        : 300.0;
    return QRView(
      key: qrKey,
      onQRViewCreated: _onQRViewCreated,
      overlay: QrScannerOverlayShape(
          borderColor: Colors.red,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: scanArea),
      onPermissionSet: (ctrl, p) => _onPermissionSet(context, ctrl, p),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    setState(() {
      this.controller = controller;
    });
    controller.scannedDataStream.listen((scanData) {
      setState(() {
        result = scanData.code.toString();
        var str = result.split(",");
        print(str);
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
                value.putIfAbsent(
                    t[0].trim(), () => [t[1].trim(), s[0].trim()]);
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
        print(value);
      });
    });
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
            value.putIfAbsent(
                t[0].trim(), () => [t[1].trim(), s[0].trim()]);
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
  void _onPermissionSet(BuildContext context, QRViewController ctrl, bool p) {
    log('${DateTime.now().toIso8601String()}_onPermissionSet $p');
    if (!p) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('no Permission')),
      );
    }
  }

  save() async {
    print('object');
    Map<String, dynamic> body = {};
    body['driverName'] = value['Name'];
    body['driverMobileNumber']= user['mobileNumber'];
    body['dob'] = value['DOB'];
    body['licenceNumber'] = value['DLNO'];
   var licenceExpiryDate = value['Validity'].substring(4, value['Validity'].length);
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
    List licenseList=[];
    for (int j = 0; j < licenseTypeList.length; j++) {
      for(int k=0;k<drivingEnumList.length;k++){
        if(licenseTypeList[j].trim()==drivingEnumList[k]['cdValue']){
          licenseList.add(drivingEnumList[k]['codesDtlSno']);
        }
      }
    }
    var data = licenseList
        .toString()
        .replaceAll('[', '{')
        .replaceAll(']', '}');
    print('drivinggg${licenseList}');
    body['drivingLicenceType'] = data;
    print('licenseList$licenseList');
    print("body$body");
    var result = (await apiService?.post("8053", "/api/create_driver", body));
    print("result$result");
    if(result!=null&& result['data']!=null){
      user['driverSno']=result['data']['driverSno'];
      tokenStorage?.saveUser(user);
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(
          builder: (context) => Home()), (Route route) => false);
      // commonService?.presentToast('Driver License Add Successfully');
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  getDriverTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'driving_type_cd'};
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    drivingEnumList = result['data'];
    print("drivingEnumListresult$drivingEnumList");
    setState(() {});
  }
}
