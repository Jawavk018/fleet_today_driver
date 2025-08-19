import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:driver/color/colors.dart';
import 'package:driver/cropper/app_helper.dart';
import 'package:driver/service/photoService/photoservice.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../home/home.dart';
import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';

class Fuel extends StatefulWidget {
  const Fuel({Key? key}) : super(key: key);
  @override
  State<Fuel> createState() => _FuelState();
}

class _FuelState extends State<Fuel> {
  ApiService? apiService = ApiService();
  TokenService? tokenService = TokenService();
  CommonService? commonService = CommonService();
  MediaServices mediaServices = MediaServices();
  List media = [{}, {}, {}];
  bool _isDisbled = true;
  bool isLoading = false;

  final _picker = ImagePicker();
  dynamic bunkImage;
  dynamic odoImage;
  dynamic tankImage;
  File? _croppedImage;
  // File? PickedFile;

  final form = FormGroup({
    "odoMeterValue": FormControl(validators: [Validators.required]),
    "fuelQuantity": FormControl(validators: [Validators.required]),
    "isFilled": FormControl(validators: [Validators.required]),
    "fuelAmount": FormControl(),
    "pricePerLtr": FormControl(validators: [Validators.required]),
    "fuelFillTypeCd": FormControl(),
  });
  late String currentOdoMeterValue = '';
  double _volume = 0;
  Timer? _debounce;

  List filledList = [
    {
      'Status': true,
      'value': 'Yes',
    },
    {
      'Status': false,
      'value': 'No',
    }
  ];

  late var user;

  // var fuelQuantity;
  //
  // var pricePerLtr;

  @override
  void initState() {
    user = tokenService?.getUser();
    print("user$user");
    setState(() {});
    checkOdoMeterReading();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(
          color: white, //change your color here
        ),
        title: const Text('Fuel Details', style: TextStyle(color: white),),
      ),
      body: ListView(
        children: [
          ReactiveForm(
            formGroup: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 40, horizontal: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                        GestureDetector(
                            onTap: () async {
                              setState(() => {});
                              _bunkCamera(context);
                            },
                            child: bunkImage != null
                                ? Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                        border: Border.all(
                                            color: Colors.black12, width: 1),
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(10)),
                                        color: Colors.grey,
                                        image: DecorationImage(
                                          image: FileImage(File(bunkImage)!),
                                          fit: BoxFit.cover,
                                        )),
                                    // child:
                                    // Image.file(
                                    //   fileImage!,
                                    //            height: 250,
                                    //                    ),
                                  )
                                : Icon(
                                    Icons.photo_camera_outlined,
                                    color: Colors.grey,
                                    size: 55.0,
                                  )),
                        Text('Fuel Pump Reading')
                          ],
                        ),
                      ),

                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  setState(() => {});
                                  _odoMeterCamera(context);
                                },
                                child: odoImage != null
                                    ? Container(
                                        width: 90,
                                        height: 90,
                                        decoration: BoxDecoration(
                                            border: Border.all(
                                                color: Colors.black12, width: 1),
                                            borderRadius: const BorderRadius.all(
                                                Radius.circular(10)),
                                            color: Colors.grey,
                                            image: DecorationImage(
                                              image: FileImage(File(odoImage)!),
                                              fit: BoxFit.cover,
                                            )),
                                      )
                                    : Icon(
                                        Icons.photo_camera_outlined,
                                        color: Colors.grey,
                                        size: 55.0,
                                      ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 17.0),
                                child: Text('Odometer Image'),
                              )
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            GestureDetector(
                                onTap: () async {
                                  setState(() => {});
                                  _tankCamera(context);
                                },
                                child: tankImage != null
                                    ? Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Colors.black12, width: 1),
                                      borderRadius: const BorderRadius.all(
                                          Radius.circular(10)),
                                      color: Colors.grey,
                                      image: DecorationImage(
                                        image: FileImage(File(tankImage)!),
                                        fit: BoxFit.cover,
                                      )),
                                  // child:
                                  // Image.file(
                                  //   fileImage!,
                                  //            height: 250,
                                  //                    ),
                                )
                                    : const Icon(
                                  Icons.photo_camera_outlined,
                                  color: Colors.grey,
                                  size: 55.0,
                                )),
                            const Text('Fuel Tank Image')
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Padding(
                        padding: EdgeInsets.only(
                          left: 10,
                          top: 10,
                        ),
                        child: Text('Tank filled or not ?'),
                      ),
                    ]),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    for (var fill in filledList)
                      Expanded(
                        child: ReactiveRadioListTile<dynamic>(
                          formControlName: 'isFilled',
                          title: Text(
                            fill['value'],
                            style: const TextStyle(fontSize: 17.0),
                          ),
                          value: fill["Status"]?.toString(),
                          onChanged: (value) {
                            print('Value${value.value}');
                            setState(() {});
                            _on_change_validate();
                          },
                        ),
                      ),
                  ],
                ),

                const SizedBox(
                  height: 10,
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 10.0),
                  child: Text("Odometer Value", textAlign: TextAlign.start),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: ReactiveTextField(
                    onChanged: _on_change_validate(),
                    formControlName: 'odoMeterValue',
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "",
                    ),
                    validationMessages: {
                      ValidationMessage.required: (error) =>
                          "Please Enter  Value",
                    },
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 10.0),
                  child: Text("Fuel Quantity", textAlign: TextAlign.start),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: ReactiveTextField(
                    // onChanged: _on_change_validate(),
                    onChanged: (value){
                      // _on_change_validate();
                      print('Value${value.value}');
                      var result = errorCheck();
                      print("RESULT$result");
                      if(result){
                        commonService?.presentToast("Your Fuel Quantity more then tank Capacity..");
                      }
                      setState(() {});
                      _on_change_validate();
                    },
                    formControlName: 'fuelQuantity',
                    decoration: InputDecoration(
                      labelText: 'Enter Fuel Quality',
                      border: OutlineInputBorder(),
                      hintText: "",
                    ),
                    validationMessages: {
                      ValidationMessage.required: (error) =>
                          "Please Enter  Value",
                    },
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 10.0),
                  child:
                      Text("Price per Liter Value", textAlign: TextAlign.left),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: ReactiveTextField(
                    onChanged: _on_change_validate(),
                    formControlName: 'pricePerLtr',
                    decoration: InputDecoration(
                      labelText: 'Fuel Price',
                      border: OutlineInputBorder(),
                      hintText: "",
                    ),
                    validationMessages: {
                      ValidationMessage.required: (error) =>
                          "Please Enter  Value",
                    },
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                  ),
                ),

                Center(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 20,
                      ),
                      Text('Fuel Amount', style: TextStyle(fontSize: 16)),
                      Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        child: Text('₹ ${_volume.toStringAsFixed(2)}',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                // const Padding(
                //   padding: EdgeInsets.symmetric(horizontal: 130),
                //   child: Text('Fuel Totel Amount',textAlign: TextAlign.center,),
                // ),
                //  Padding(
                //   padding: EdgeInsets.symmetric(horizontal: 150,vertical: 30),
                //   child: Text('₹ ${_volume.toStringAsFixed(2)}',style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                // ),
                const SizedBox(
                  height: 10,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Material(
        color: _isDisbled ? secondary : yellow,
        child: GestureDetector(
          // onTap: _isDisbled = true;
          onTap: () {
            setState(() {
              if (form.valid) {
                if (double.parse(currentOdoMeterValue) <=
                    double.parse(form.value['odoMeterValue'].toString())) {
                  _isDisbled = true;
                  saveVehicle();
                } else {
                  _isDisbled = false;
                  isLoading = false;
                  commonService?.presentToast("Please check odometer value...");
                }
              }
            });
          },
          child: SizedBox(
            height: kToolbarHeight,
            width: double.infinity,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  isLoading
                      ? const SizedBox(
                          height: 25.0,
                          width: 25.0,
                          child: CircularProgressIndicator(
                              backgroundColor: Colors.white, strokeWidth: 4),
                        )
                      : Container(),
                  const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 100),
                      child: Text(
                        'Save Details',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // _on_change_validate() {
  //   if (_debounce?.isActive ?? false) _debounce!.cancel();
  //   _debounce = Timer(const Duration(milliseconds: 500), () {
  //     // do something with query
  //     setState(() {
  //       _isDisbled = !form.valid;
  //       if (form.value['odoMeterValue'] !=null && form.value['fuelQuantity'] != null) {
  //         calculation();
  //       }
  //     });
  //   });
  // }

  _on_change_validate() {
    // print("hghghghghghgytyjhj");
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      // do something with query
      setState(() {
        _isDisbled = !form.valid;
        if (form.valid) {
          calculation();
        }
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  saveVehicle() async {
    var mediaList=[];
    for(int i=0;i<media.length;i++){
      if(media[i]?.length>0){
        mediaList.add(media[i]);
      }
    }
    isLoading = true;
    _debounce?.cancel();
    setState(() {});
    checkOdoMeterReading();
    Map<String, dynamic> body = {};
    body['driverSno'] = user['driverSno'];
    body['orgSno'] = user['orgSno'];
    body['vehicleSno'] = user['driverInfo']['vehicleSno'];
    body['driverAttendanceSno'] = user['driverInfo']['driverAttendanceSno'];
    body['media'] = mediaList;
    body['odoMeterValue'] = form.value['odoMeterValue'];
    body['fuelQuantity'] = form.value['fuelQuantity'];
    body['isFilled'] = form.value['isFilled'];
    body['fuelAmount'] = _volume;
    body['pricePerLtr'] = form.value['pricePerLtr'];
    body['bunkSno'] = user['bunkSno'] ?? null;
    body['fuelSno'] = user['fuelSno'] ?? null;
    body['acceptStatus'] = false;
    body['isCalculated'] = false;
    body['filledDate'] =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    print('body$body');
    var result = (await apiService?.post("8053", "/api/insert_fuel", body));
    print("getData$result");
    if (result!["data"] != null) {
      isLoading = false;
      _isDisbled = false;

      setState(() {
        user['fuelSno'] = result!['data'][0]['fuelSno'];
        user['reportId']= result!['data'][0]['reportId'];
        if(result!['data'][0]['driverAttendanceSno']!=null){
          user['driverInfo']['driverAttendanceSno']=result!['data'][0]['driverAttendanceSno'];
        }
        tokenService?.saveUser(user);
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
            Home()), (Route<dynamic> route) => false);
      });
    }
  }

  void _bunkCamera(BuildContext context) async {
    print("Sriram");
    final _bunkImage = await ImagePicker()
        .getImage(source: ImageSource.camera, imageQuality: 25);
    if (_bunkImage != null) {
      var _croppedImage = (await AppHelper.cropImage(File(_bunkImage.path)));
      if (_croppedImage == null) {
        return;
      }
      bunkImage = _croppedImage.path;
      setState(() {});
      print("bunkImage ${bunkImage.runtimeType}");
      var result = await mediaServices.cameraFiles(File(bunkImage), bunkImage);
      result['keyName'] = "fuelReading";
      media[0] = result;
      print("result $result");
    }
  }

  void _odoMeterCamera(BuildContext context) async {
    final _odoImage = await ImagePicker()
        .getImage(source: ImageSource.camera, imageQuality: 25);
    if (_odoImage != null) {
      var _croppedImage = (await AppHelper.cropImage(File(_odoImage.path)));
      if (_croppedImage == null) {
        return;
      }
      odoImage = _croppedImage.path;
      setState(() {});
      print("odoImage ${odoImage.runtimeType}");
      var result = await mediaServices.cameraFiles(File(odoImage), odoImage);
      result['keyName'] = "OdoReading";
      media[1] = result;
      print("result $result");
    }
    //  _croppedImage = await AppHelper.cropImage(File(pickedFile!.path));
    // setState(() {
    // });
    // if (_croppedImage == null) {
    //   return;
    // }
    // PickedFile = File(_croppedImage.path);
    //
    // setState(() {
    // });
    //
    // print("PickedFile$PickedFile");
    // var result = await mediaServices.cameraFiles(
    //       pickedFile, _croppedImage.path);
    //   result['keyName'] = "odoMeterValue";
    //   media.add(result);
    //   print("startImage$result");
  }

  void _tankCamera(BuildContext context) async {
    print("Sriram");
    final _tankImage = await ImagePicker()
        .getImage(source: ImageSource.camera, imageQuality: 25);
    if (_tankImage != null) {
      var _croppedImage = (await AppHelper.cropImage(File(_tankImage.path)));
      if (_croppedImage == null) {
        return;
      }
      tankImage = _croppedImage.path;
      setState(() {});
      print("bunkImage ${tankImage.runtimeType}");
      var result = await mediaServices.cameraFiles(File(tankImage), bunkImage);
      result['keyName'] = "tankReading";
      media[2] = result;
      print("result $result");
    }
  }

  calculation() async {
    String fuelQuantity = form.value['fuelQuantity'].toString();
    String pricePerLtr = form.value['pricePerLtr'].toString();
    _volume = (double.parse(fuelQuantity) * double.parse(pricePerLtr));
    print(form.value['fuelQuantity'].runtimeType);
  }

  checkOdoMeterReading() async {
    Map<String, dynamic> params = {};
    params['vehicleSno'] = user['driverInfo']['vehicleSno'];
    var result =
        (await apiService?.get("8055", "/api/check_odometer_reading", params));
    print("result$result");
    if (result['data'][0]['currentOdoMeterValue'] != null) {
      currentOdoMeterValue =
          result['data'][0]['currentOdoMeterValue'].toString();
      print(result);
      form.patchValue({
        "odoMeterValue": currentOdoMeterValue,
      });
      setState(() {});
    }

    // print("result$result");
  }

  errorCheck(){
    if( int.parse(form.value['fuelQuantity'].toString()) > (user["fuelTankCapacity"])){
      print("Your Value is greater");
      return true;
    }else{
      return false;
    }
  }
}
