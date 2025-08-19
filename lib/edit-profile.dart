import 'dart:async';

import 'package:driver/home/home.dart';
import 'package:driver/service/commonservice/commonservice.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:multi_select_flutter/chip_display/multi_select_chip_display.dart';
import 'package:multi_select_flutter/util/multi_select_item.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:intl/intl.dart';
import 'package:multi_select_flutter/dialog/multi_select_dialog_field.dart';
import '../service/apiservice/apiservice.dart';
import 'package:driver/service/photoService/photoservice.dart';
import '../service/tokenservice/tokenservice.dart';

import 'dart:io';

import 'Job/RentSource.dart';
import 'color/colors.dart';
import 'cropper/app_helper.dart';

class editProfile extends StatefulWidget {
  final profile;
  final dynamic? job;
  final type;
  const editProfile({Key? key, this.profile, this.job, this.type}) : super(key: key);

  @override
  State<editProfile> createState() => _editProfileState();
}

class _editProfileState extends State<editProfile> {
  ApiService? apiService = ApiService();
  MediaServices mediaServices = MediaServices();
  CommonService? commonService = CommonService();
  TokenService? tokenStorage = TokenService();

  TextEditingController dateInput = TextEditingController();
  TextEditingController expiryDateInput = TextEditingController();
  TextEditingController transportexpiryDateInput = TextEditingController();


  DateTime selectedStartDate = DateTime.now();
  late var profile;
  late var user = {};
  late var profileList = [];
  late var mediaList = [];
  late var deleteMediaList = [];
  late var deleteProfileMediaList = [];
  late var driverProfile = [];
  bool sameAsMobile = false;

  var source = {};
  String sourceLocation = '';


  String profileImage = '';
  late var media = [];
  late var drivingEnumList = [];
  late var driverBloodList = [];
  late var districtList = [];
  bool _validate = false;
  bool isLoading = false;
  bool isSameAsMob = false;
  bool isDisabled = true;
  Timer? _debounce;

  late var licenceFrontMedia = [];
  late var licenceBackMedia = [];
  String licenceFrontImage = '';
  String licenceBackImage = '';

  @override
  void initState() {
    user = tokenStorage?.getUser();
    profileList.add(widget.profile);
    print("userrrr$profileList");
    print('TYPE${widget.type}');
    super.initState();
    getDriverTypeEnum();
    getDriverBloodGroup();
    getDistrict();

    profile = FormGroup({
      "driverSno": FormControl(value: user['driverSno']),
      "mediaSno": FormControl(value: null),
      "licenceFrontSno": FormControl(value: null),
      "licenceBackSno": FormControl(value: null),
      "certificateSno": FormControl(value: null),
      "driverName": FormControl(value: null, validators: [Validators.required]),
      "dob": FormControl(value: null, validators: [Validators.required]),
      "fatherName": FormControl(value: null),
      "address": FormControl(value: null),
      "currentAddress":FormControl(value: null),
      "driverMobileNumber":
          FormControl(value: null, validators: [Validators.required]),
      "whatsappNumber": FormControl(value: null),
      "bloodGroupCd": FormControl(value: null),
      "currentDistrict": FormControl(value: null),
      "licenceNumber":
          FormControl(value: null, validators: [Validators.required]),
      "licenceExpiryDate": FormControl(value: null, validators: [Validators.required]),
      "transportlicenceExpiryDate": FormControl(value: null),
      "drivingLicenceType": FormControl(value: null, validators: [Validators.required]),
      "description": FormControl(value: null),
    });
    profile.patchValue({
      'driverMobileNumber' : user['mobileNumber']
    });
  }

  TextEditingController currentAddress = TextEditingController();

  PickedFile? imageFile;
  Future getImage(int type) async {
    PickedFile? pickedImage = await ImagePicker().getImage(
        source: type == 1 ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 50);
    return pickedImage;
  }

  @override
  void dispose() {
    super.dispose();
    _debounce?.cancel();
  }

  Future<void> _showChoiceDialog(BuildContext context, {required String mediaType}) {
    print('STRING=======SSaaa${mediaType}');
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
                    onTap: () {
                      _openGallery(context, mediaType);
                      Navigator.pop(context);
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
                    onTap: () {
                      _openCamera(context, mediaType);
                      Navigator.pop(context);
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
        title: user['driverSno'] == null  ?  const Text('Add Profile', style: TextStyle(color: white),) : const Text('Edit Profile',style: TextStyle(color: white)),
      ),
      body: Container(
        child: ListView(
          children: [
            ReactiveForm(
                formGroup: profile,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          setState(() => {});
                          _showChoiceDialog(context, mediaType: "profile");
                        },
                        child: media != null ? Container(
                          height: 100,
                          width: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.black12, width: 1),
                              borderRadius: const BorderRadius.all(Radius.circular(50)),
                              color: Colors.grey,
                              image: DecorationImage(
                                image: media.isNotEmpty && media[0]['isUploaded'] != null ?
                                NetworkImage(media[0]['mediaUrl']) : FileImage(File(profileImage)!) as ImageProvider,
                                fit: BoxFit.cover,
                              )),
                        ) : CircleAvatar(
                          backgroundImage: AssetImage('assets/profile.png'),
                          radius: 60,
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: ReactiveTextField(
                          formControlName: 'driverName',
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
                          },
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: TextField(
                          controller: dateInput,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                            labelText: "Date of Birth*",
                            // errorText: _validate ? 'Date of Birth is required' : null,
                          ),
                          onChanged: onChangeValidate(),
                          readOnly: true,
                          onTap: () async {
                            if(user['driverDtl']?["kycStatus"] != '19') {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime(selectedStartDate.year - 18, selectedStartDate.month, selectedStartDate.day),
                                  firstDate: DateTime(1950),
                                  lastDate: DateTime(selectedStartDate.year - 18, selectedStartDate.month, selectedStartDate.day));
                              if (pickedDate != null) {
                                print(pickedDate);
                                String formattedDate =
                                DateFormat('dd-MM-yyyy').format(pickedDate);
                                print(formattedDate);
                                dateInput.text = formattedDate;
                                profile.patchValue({
                                  "dob":
                                  DateFormat('yyyy-MM-dd').format(pickedDate)
                                });
                                setState(() {
                                  // dateInput.text.isEmpty ? _validate = true : _validate = false;
                                });
                              } else {
                                print("Date is not selected");
                              }
                            }
                          },
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: ReactiveTextField(
                          formControlName: 'fatherName',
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
                            label: Text("Father Name"),
                          ),
                          // onChanged: onChangeValidate(),
                          // validationMessages: {
                          //   ValidationMessage.required: (error) {
                          //     return "Father Name is required";
                          //   }
                          // },
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 15.0,vertical: 10.0),
                        child: ReactiveTextField(
                          readOnly: true,
                          formControlName: 'driverMobileNumber',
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
                          },
                        ),
                      ),
                    ( profile.control('whatsappNumber').value == null || profile.control('whatsappNumber').value == '') ? CheckboxListTile(
                        title: Text('Same as Mobile Number'),
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: sameAsMobile,
                        onChanged: (value) {
                          setState(() {
                            sameAsMobile = value!;
                            if (value) {
                              profile.control('whatsappNumber').value = profile.control('driverMobileNumber').value;
                            } else {
                              profile.control('whatsappNumber').value = null;
                            }
                            if (profile.control('whatsappNumber').value != null && profile.control('whatsappNumber').value != '') {
                              sameAsMobile = false;
                            }
                          });
                        },
                      ) : Container(),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 15.0,vertical: 10.0),
                        child: ReactiveTextField(
                          formControlName: 'whatsappNumber',
                          keyboardType: TextInputType.number, // Set the keyboard type to number
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                            label: Text("Whatsapp Number"),
                          ),
                          // onChanged: onChangeValidate(),
                          // validationMessages: {
                          //   ValidationMessage.required: (error) {
                          //     return "Whatsapp Number is required";
                          //   }
                          // },
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: ReactiveDropdownField<dynamic>(
                          formControlName: 'currentDistrict',
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            labelText: 'Current District ',
                            errorBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.orange),
                              borderRadius: BorderRadius.all(Radius.zero),
                            ),
                            errorStyle: TextStyle(color: Colors.orange),
                          ),
                          items: districtList!
                              .map((e) => DropdownMenuItem(
                            value: e['districtSno'].toString(),
                            child: Text(e['districtName'].toString()),
                          ))
                              .toList(),
                          onChanged: onChangeValidate(),
                        ),
                      ),

                      // Container(
                      //   margin: const EdgeInsets.all(15.0),
                      //   child: MultiSelectDialogField(
                      //     buttonIcon: Icon(Icons.arrow_drop_down),
                      //     cancelText: const Text('Cancel'),
                      //     dialogHeight: 200,
                      //     decoration: BoxDecoration(
                      //       border: Border.all(color: Colors.black38),
                      //       borderRadius: BorderRadius.circular(5),
                      //     ),
                      //     items: districtList != null &&
                      //         districtList.isNotEmpty
                      //         ? districtList
                      //         .map((dynamic e) => MultiSelectItem(
                      //         e['districtSno'], e['districtName']))
                      //         .toList()
                      //         : [],
                      //     // initialValue: widget.profile[0]['drivingLicenceType'],
                      //     title: Text("Driving Licence Type"),
                      //     // chipDisplay: MultiSelectChipDisplay.none(),
                      //     onConfirm: (results) {
                      //       profile.patchValue(
                      //           {'districtSno': results});
                      //     },
                      //   ),
                      // ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: ReactiveTextField(
                          formControlName: 'licenceNumber',
                          readOnly: user['driverDtl']?["kycStatus"] == '19' ? true:false,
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
                            label: Text("Licence Number *"),
                          ),
                          onChanged: onChangeValidate(),
                          validationMessages: {
                            ValidationMessage.required: (error) {
                              return "Licence Number is required";
                            }
                          },
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: TextField(
                          controller: expiryDateInput,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                            labelText: "Licence Expiry Date*",
                            // errorText: _validate ? 'Date of Birth is required' : null,
                          ),
                          onChanged: onChangeValidate(),
                          readOnly: true,
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(selectedStartDate.year + 20, selectedStartDate.month, selectedStartDate.day));
                            if (pickedDate != null) {
                              print(pickedDate);
                              String formattedDate =
                                  DateFormat('dd-MM-yyyy').format(pickedDate);
                              print(formattedDate);
                              expiryDateInput.text = formattedDate;
                              profile.patchValue({
                                "licenceExpiryDate":
                                    DateFormat('yyyy-MM-dd').format(pickedDate)
                              });
                              setState(() {
                                // dateInput.text.isEmpty ? _validate = true : _validate = false;
                              });
                            } else {
                              print("Date is not selected");
                            }
                          },
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: TextField(
                          controller: transportexpiryDateInput,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                            labelText: "Transport Licence Expiry Date",
                            // errorText: _validate ? 'Date of Birth is required' : null,
                          ),
                          // onChanged: onChangeValidate(),
                          readOnly: true,
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(Duration(days:1850)));
                            if (pickedDate != null) {
                              print(pickedDate);
                              String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
                              transportexpiryDateInput.text = formattedDate;
                              profile.patchValue({
                                "transportlicenceExpiryDate":
                                DateFormat('yyyy-MM-dd').format(pickedDate)
                              });
                              setState(() {
                                // dateInput.text.isEmpty ? _validate = true : _validate = false;
                              });
                            } else {
                              print("Date is not selected");
                            }
                          },
                        ),
                      ),

                      Container(
                        // height: 40.0,
                        margin: const EdgeInsets.all(10.0),
                        child: ReactiveDropdownField<dynamic>(
                          formControlName: 'bloodGroupCd',
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            labelText: 'Blood Group',
                          ),
                          validationMessages: {
                            ValidationMessage.required: (error) {
                              return ("Please select Payment Terms");
                            }
                          },
                          items: driverBloodList!
                              .map((e) => DropdownMenuItem(
                            value: e['codesDtlSno'].toString(),
                            child: Text(e['cdValue'].toString()),
                          ))
                              .toList(),
                        ),
                      ),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 20.0),
                            child: Text(" Licence Type *",style: TextStyle(fontSize: 16),),
                          ),
                           Container(
                            margin: const EdgeInsets.all(15.0),
                            child: MultiSelectDialogField(
                              searchable: true,
                              buttonIcon: Icon(Icons.arrow_drop_down),
                              cancelText: const Text('Cancel'),
                              dialogHeight: 200,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.black38),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              onSelectionChanged: onChangeValidate(),
                              items: drivingEnumList != null &&
                                  drivingEnumList.isNotEmpty
                                  ? drivingEnumList
                                  .map((dynamic e) => MultiSelectItem(
                                  e['codesDtlSno'], e['cdValue']))
                                  .toList()
                                  : [],
                              // initialValue: user['driverSno']!=null ?  widget.profile[0]?['drivingLicenceType']!=[] ?  widget.profile[0]?['drivingLicenceType']: [] : [],
                              initialValue: user['driverSno'] != null ? widget.profile!=null?widget.profile[0]['drivingLicenceType']:drivingEnumList : (profile.value['drivingLicenceType'] != null ? profile.value['drivingLicenceType'] : []),
                              title: Text("Driving Licence Type *",style: TextStyle(fontSize: 14)),
                              onConfirm: (results) {
                                print("results${results}");
                                profile.patchValue(
                                    {'drivingLicenceType': results});
                                print("profile${profile.value}");
                              },
                            ),
                          ),
                        ],
                      ),

                      Container(
                        margin: const EdgeInsets.all(15.0),
                        child: ReactiveTextField(
                          formControlName: 'address',
                          keyboardType: TextInputType.multiline,
                          maxLines: 2,
                          // maxLength: 1000,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                            prefixIcon: Icon(Icons.home),
                            errorBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.red),
                              borderRadius: BorderRadius.all(Radius.zero),
                            ),
                            errorStyle: TextStyle(color: Colors.red),
                            label: Text("Address"),
                          ),
                          // onChanged: onChangeValidate(),
                          // validationMessages: {
                          //   ValidationMessage.required: (error) {
                          //     return "Address is required";
                          //   }
                          // },
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18.0,vertical: 6.0),
                        child: TextField(
                          autofocus: false,
                          // readOnly: true,
                          controller: currentAddress,
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>  RentSource(type: widget.job!=null ? widget.job['userLocation'] : 'source')),
                            );
                            print("TTTTT$result");
                            if (result != null) {
                              source = result;
                              if (result['place'] != null && result['place']
                                  .trim()
                                  .isNotEmpty) {
                                // sourcePlace.text = result['place'];
                                print('${result['place']}');
                                sourceLocation = result['place'];
                                List<String> parts = sourceLocation.split(',').map((part) => part.trim()).where((part) => part.isNotEmpty).toList();
                                sourceLocation = parts.join(', ');
                                print('GDHD$sourceLocation');
                                // List<String> parts = sourceLocation.split(',');
                                // String result1 = parts[0].trim();
                                // sourceLocation = result1;
                                // print('GDHD$sourceLocation');
                                // currentAddress.text = sourceLocation;
                                // profile.patchValue(
                                //     {'currentAddress': result['place']});
                                if (sourceLocation.isNotEmpty) {
                                  print('${sourceLocation}');
                                  currentAddress.text = sourceLocation;
                                  profile.patchValue({'currentAddress': sourceLocation});
                                }
                              }
                            }

                            // getCurrentSource();
                          },
                          onChanged: onChangeValidate(),
                          decoration: InputDecoration(
                            labelText: 'Current Address',
                            border: OutlineInputBorder(),
                            hintText: "",
                          ),

                          textInputAction: TextInputAction.next,
                        ),
                      ),

                      // Container(
                      //   margin: const EdgeInsets.all(15.0),
                      //   child: ReactiveTextField(
                      //     formControlName: 'currentAddress',
                      //     keyboardType: TextInputType.multiline,
                      //     maxLines: 2,
                      //     // maxLength: 1000,
                      //     decoration: const InputDecoration(
                      //       border: OutlineInputBorder(
                      //         borderRadius: BorderRadius.all(
                      //           Radius.circular(8),
                      //         ),
                      //       ),
                      //       prefixIcon: Icon(Icons.home),
                      //       errorBorder: OutlineInputBorder(
                      //         borderSide: const BorderSide(color: Colors.red),
                      //         borderRadius: BorderRadius.all(Radius.zero),
                      //       ),
                      //       errorStyle: TextStyle(color: Colors.red),
                      //       label: Text("Current Address"),
                      //     ),
                      //     // onChanged: onChangeValidate(),
                      //     // validationMessages: {
                      //     //   ValidationMessage.required: (error) {
                      //     //     return "Address is required";
                      //     //   }
                      //     // },
                      //   ),
                      // ),
                      SizedBox(height: 30,),
                        Column(
                          children: [
                            FlipCard(
                              fill: Fill.fillBack,
                              direction: FlipDirection.HORIZONTAL, // default
                              front: Container(
                                height: 230,
                                  width: 320,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: Color(0XFF030D31),
                                  ),
                                child: Column(
                                  children: [
                                    Container(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            Container(
                                              height: 180,
                                              width: 320,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                  border: Border.all(color: Colors.black12, width: 1),
                                                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                                                  color: Color(0XFFF9F2F2),
                                                  image: DecorationImage(
                                                    image: licenceFrontMedia.isNotEmpty && licenceFrontMedia[0]['isUploaded'] != null ?
                                                    NetworkImage(licenceFrontMedia[0]['mediaUrl']) : FileImage(File(licenceFrontImage)!) as ImageProvider,
                                                    fit: BoxFit.cover,
                                                  )
                                              ),
                                                child: licenceFrontMedia.isEmpty?GestureDetector(
                                                    onTap: () async {
                                                      setState(() => {});
                                                      _showChoiceDialog(context, mediaType: "frontPage");
                                                    },
                                                    child: Image(image: AssetImage('assets/camera.png'))):Text('')
                                            )
                                          ],
                                        ),
                                      ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Align(
                                            alignment: Alignment.topLeft,
                                            child: Padding(
                                              padding: const EdgeInsets.only(top:10.0, left: 15.0),
                                              child: Text('Licence Front', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),),
                                            )),
                                        Padding(
                                          padding: const EdgeInsets.only(top:5.0, right: 15.0),
                                          child: Row(
                                            children: [
                                              // widget.profile != null && widget.type == 'editProfile' && widget.profile[0]['licenceFrontMedia'] != null? InkWell(
                                              //     onTap: () async {
                                              //       setState(() => {});
                                              //       _showChoiceDialog(context, mediaType: "frontPage");
                                              //     },
                                              //     child: Image(
                                              //       image: AssetImage('assets/camera.png'),height: 40, width: 40,)
                                              // ) :Text(''),
                                              InkWell(
                                                  onTap: () async {
                                                    setState(() => {});
                                                    print('Press The Close Icon');
                                                    _onCloseButtonPressed(mediaType: "frontPage");
                                                  },
                                                  child: Image(image: AssetImage('assets/close_icon.png'),height: 40, width: 40,)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              back: Container(
                                height: 230,
                                width: 320,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Color(0XFF030D31),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        children: [
                                          Container(
                                              height: 180,
                                              width: 320,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                  border: Border.all(color: Colors.black12, width: 1),
                                                  borderRadius: const BorderRadius.all(Radius.circular(20)),
                                                  color: Color(0XFFF9F2F2),
                                                  image: DecorationImage(
                                                    image: licenceBackMedia.isNotEmpty && licenceBackMedia[0]['isUploaded'] != null ?
                                                    NetworkImage(licenceBackMedia[0]['mediaUrl']) : FileImage(File(licenceBackImage)!) as ImageProvider,
                                                    fit: BoxFit.cover,
                                                  )
                                              ),
                                              child: licenceBackMedia.isEmpty? GestureDetector(
                                                  onTap: () async {
                                                    setState(() => {});
                                                    _showChoiceDialog(context, mediaType: "backPage");
                                                  },
                                                  child: Image(image: AssetImage('assets/camera.png'))):Text('')
                                          )
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Align(
                                            alignment: Alignment.topLeft,
                                            child: Padding(
                                              padding: const EdgeInsets.only(top:10.0, left: 15.0),
                                              child: Text('Licence Back', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),),
                                            )),
                                        Padding(
                                          padding: const EdgeInsets.only(top:5.0, right: 15.0),
                                          child: Row(
                                            children: [
                                              // widget.profile != null && widget.type == 'editProfile' && widget.profile[0]['licenceBackMedia'] != null? InkWell(
                                              //     onTap: () async {
                                              //       setState(() => {});
                                              //       _showChoiceDialog(context, mediaType: "backPage");
                                              //     },
                                              //     child: Image(
                                              //       image: AssetImage('assets/camera.png'),height: 40, width: 40,)
                                              // ):Text(''),
                                              InkWell(
                                                  onTap: () async {
                                                    setState(() => {});
                                                    print('Press The Close Icon');
                                                    _onCloseButtonPressed(mediaType: "backPage");
                                                  },
                                                  child: Image(image: AssetImage('assets/close_icon.png'),height: 40, width: 40,)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      // ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        child: Card(
                          elevation: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                            ],
                          ),
                        ),
                      ),

                      SizedBox(
                        height: 45,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: isDisabled ? Colors.yellow :Colors.orangeAccent
                              ),
                          onPressed: () {
                            if(isLoading == false) {
                              user['driverSno'] == null ? isDisabled ? null : goToAddProfile() : isDisabled ? null : goToEditProfile() ;
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              isLoading
                                  ? const SizedBox(
                                      height: 25.0,
                                      width: 25.0,
                                      child: CircularProgressIndicator(
                                          backgroundColor: Colors.white,
                                          strokeWidth: 4),
                                    )
                                  : Container(),
                               Padding(
                                padding: const EdgeInsets.all(10),
                                child: Text(user['driverSno'] == null  ? "Add Profile" : "Update Profile",
                                    style: const TextStyle(fontSize: 16, color: white)),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ))
          ],
        ),
      ),
    );
  }

  void _onCloseButtonPressed({required String mediaType}) {
    setState(() {
      if (mediaType == 'frontPage') {
        // Clear the data related to the front image
        licenceFrontMedia = [];
        licenceFrontImage = ''; // Assuming licenceFrontImage is not a List
      } else if (mediaType == 'backPage') {
        // Clear the data related to the back image
        licenceBackMedia = [];
        licenceBackImage = ''; // Assuming licenceBackImage is not a List
      }
    });
  }

  void _openGallery(BuildContext context, String mediaType) async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    print("pickedFile$pickedFile");
    if (pickedFile!.path.isNotEmpty) {
      if (pickedFile != null) {
        var _croppedImage = (await AppHelper.cropImage(File(pickedFile.path)));
        if (_croppedImage == null) {
          return;
        }
        if (mediaType == 'profile') {
          if (widget.type == 'editProfile') {
            media = [];
          }
          profileImage = _croppedImage.path;
          var result =
          await mediaServices.cameraFiles(File(profileImage), profileImage);
          media.add(result);
          profile.control('mediaSno').reset(value: media[0]['mediaUrl']);
        }
        if (mediaType == 'frontPage') {
          if (widget.type == 'editProfile') {
            licenceFrontMedia = [];
          }
          licenceFrontImage = _croppedImage.path;
          var frontImageResult =
          await mediaServices.cameraFiles(
              File(licenceFrontImage), licenceFrontImage);
          licenceFrontMedia.add(frontImageResult);
          profile.control('licenceFrontSno').reset(
              value: licenceFrontMedia[0]['mediaUrl']);
        }
        if (mediaType == 'backPage') {
          if (widget.type == 'editProfile') {
            licenceBackMedia = [];
          }
          licenceBackImage = _croppedImage.path;
          var backImageResult =
          await mediaServices.cameraFiles(
              File(licenceBackImage), licenceBackImage);
          licenceBackMedia.add(backImageResult);
          profile.control('licenceBackSno').reset(
              value: licenceBackMedia[0]['mediaUrl']);
        }
        setState(() {});
      }
    }
  }

  void _openCamera(BuildContext context, String mediaType) async {
    final pickedFile = await ImagePicker().getImage(
      source: ImageSource.camera,
    );
    print("pickedFile$pickedFile");
    if (pickedFile != null) {
      print("pickedFile$pickedFile");
      var _croppedImage = await AppHelper.cropImage(File(pickedFile.path));
      if (_croppedImage == null) {
        return;
      }
      if (mediaType == 'profile') {
        if (widget.type == 'editProfile') {
          media = [];
        }
        profileImage = _croppedImage.path;
        var result =
        await mediaServices.cameraFiles(
            File(profileImage), profileImage);
        media.add(result);
        print('padhu****${media}');
      }
      if (mediaType == 'frontPage') {
        if (widget.type == 'editProfile') {
          licenceFrontMedia = [];
        }
        licenceFrontImage = _croppedImage.path;
        var frontImageResult =
        await mediaServices.cameraFiles(
            File(licenceFrontImage), licenceFrontImage);
        licenceFrontMedia.add(frontImageResult);
        print('padhu****${licenceFrontMedia}');
      }
      if (mediaType == 'backPage') {
        if (widget.type == 'editProfile') {
          licenceBackMedia = [];
        }
        licenceBackImage = _croppedImage.path;
        var backImageResult =
        await mediaServices.cameraFiles(
            File(licenceBackImage), licenceBackImage);
        licenceBackMedia.add(backImageResult);
        print('padhu****${licenceBackMedia}');
      }
    }
  }

  getDriverTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'driving_type_cd'};
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    drivingEnumList = result['data'];
    print("drivingEnumListresult$drivingEnumList");
    setState(() {});
    if (widget.profile != null && drivingEnumList.isNotEmpty) {
      setProfileValue();
    }
  }

  setProfileValue() {
    profile.patchValue({
      "driverName": widget.profile[0]?['driverName'] != null ? (widget.profile[0]?['driverName'].toString()) : '',
      "driverMobileNumber": widget.profile[0]?['driverMobileNumber'] != null ? (widget.profile[0]?['driverMobileNumber'].toString()):"",
      "dob": widget.profile[0]?['dob'] != null ? (widget.profile[0]?['dob'].toString()):'',
      "licenceNumber": widget.profile[0]?['licenceNumber'] != null ? (widget.profile[0]?['licenceNumber'].toString()):'',
      "licenceExpiryDate": widget.profile[0]?['licenceExpiryDate'] != null ? (widget.profile[0]?['licenceExpiryDate'].toString()):'',
      "transportlicenceExpiryDate":widget.profile[0]?['transportlicenceExpiryDate'] != null ? (widget.profile[0]?['transportlicenceExpiryDate'].toString()):'',
      "address":widget.profile[0]?['address'] != null ? (widget.profile[0]?['address'].toString()):'',
      "currentAddress":widget.profile[0]?['currentAddress'] != null ? (widget.profile[0]?['currentAddress'].toString()) : '',
      "bloodGroupCd":widget.profile[0]?['bloodGroupCd'] != null ? (widget.profile[0]?['bloodGroupCd'].toString()):'',
      "currentDistrict":widget.profile[0]?['currentDistrict'],
      "whatsappNumber":widget.profile[0]?['whatsappNumber'] != null ? (widget.profile[0]?['whatsappNumber'].toString()):'',
      "fatherName":widget.profile[0]?['fatherName'] != null ? (widget.profile[0]?['fatherName'].toString()):'',
      "drivingLicenceType":widget.profile[0]?['drivingLicenceType'],
    });
    print('profileDate${profile}');

    if (widget.profile[0]?['dob'] != null) {
      dateInput.text = DateFormat('dd-MM-yyyy')
          .format(DateTime.parse(widget.profile[0]['dob']));
    }
    if (widget.profile[0]?['licenceExpiryDate'] != null) {
      expiryDateInput.text = DateFormat('dd-MM-yyyy')
          .format(DateTime.parse(widget.profile[0]['licenceExpiryDate']));
    }

    if (widget.profile[0]?['transportlicenceExpiryDate'] != null) {
    transportexpiryDateInput.text = DateFormat('dd-MM-yyyy')
        .format(DateTime.parse(widget.profile[0]?['transportlicenceExpiryDate']));
    }

    print('profileDate${widget.profile}');
    media = [];
    licenceFrontMedia = [];
    licenceBackMedia = [];
    mediaList = [];
    if(widget.profile[0]?['media'] != null){
      media.add(widget.profile[0]?['media']);
    }
    if(widget.profile[0]?['licenceFrontMedia'] != null){
      licenceFrontMedia.add(widget.profile[0]?['licenceFrontMedia']);
    }
    if(widget.profile[0]?['licenceBackMedia'] != null){
      licenceBackMedia.add(widget.profile[0]?['licenceBackMedia']);
    }
    if (widget.profile[0]?['currentAddress'] != null) {
      currentAddress.text = widget.profile[0]['currentAddress'] != null
          ? widget.profile[0]['currentAddress'].toString()
          : '';
    }
    setState(() {});
  }

  Future<void> goToAddProfile() async {
  Map<String, dynamic> body = Map.of(profile.value);
  body['drivingLicenceType'] = body['drivingLicenceType'].toSet().toString();
  body['roleCd'] = 5;
  // body['kycStatus'] = 20;
  body['appUserSno'] = user['appUserSno'];
  if(body['transportlicenceExpiryDate'] == '' || body['transportlicenceExpiryDate'] == null){
    body.removeWhere((key, value){
      return key == "transportlicenceExpiryDate";
    });
  }
  if(body['bloodGroupCd'] == '' || body['bloodGroupCd'] == null){
    body.removeWhere((key, value){
      return key == "bloodGroupCd";
    });
  }
    Map<String, dynamic> profileMediaObj = {
      "mediaSno":media.isNotEmpty && media[0]['mediaSno'] != null ? media[0]['mediaSno'] : null,
      "containerName": "Profile",
      "deleteMediaList": [],
      "mediaList": []
    };

    profileMediaObj['mediaList'] = media;
    body['media'] = profileMediaObj;
    print('profileMediaObj#######${profileMediaObj}');

    Map<String, dynamic> frontPageMediaObj = {
      "licenceFrontSno":licenceFrontMedia.isNotEmpty && licenceFrontMedia[0]['licenceFrontSno'] != null ? licenceFrontMedia[0]['licenceFrontSno'] : null,
      "containerName": "LicenceFrontPage",
      "deleteMediaList": [],
      "mediaList": []
    };
    frontPageMediaObj['mediaList'] = licenceFrontMedia;
    body['licenceFrontMedia'] = frontPageMediaObj;
    print('frontPageMediaObj#######${frontPageMediaObj}');

    Map<String, dynamic> backPageMediaObj = {
      "licenceBackSno":licenceBackMedia.isNotEmpty && licenceBackMedia[0]['licenceBackSno'] != null ? licenceBackMedia[0]['licenceBackSno'] : null,
      "containerName": "LicenceBackPage",
      "deleteMediaList": [],
      "mediaList": []
    };
    backPageMediaObj['mediaList'] = licenceBackMedia;
    body['licenceBackMedia'] = backPageMediaObj;
    print('BackPageMediaObj#######${backPageMediaObj}');

  debugPrint('body${body}');
  isLoading = true;
  var result = await apiService?.post("8053", "/api/create_driver", body);
    if(result!=null&& result['data']!=null){
      isLoading = false;
      user['driverSno'] = result['data']['driverSno'];
      if(user['driverDtl'] == null){
        user['driverDtl'] = {
          "driverName":""
        };
      }
      user['driverDtl']["driverName"] = body['driverName'];
      tokenStorage?.saveUser(user);
      if(result['data']['msg']!=null) {
        commonService?.presentToast('This Driver is Already Exists');
      } else {
        commonService?.presentToast('Driver License Add Successfully');
        // Navigator.pop(context);
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (context) =>
            Home()), (Route<dynamic> route) => false);
      }
    }
  }

  goToEditProfile() async {
    Map<String, dynamic> body = Map.of(profile.value);
    print('profile${profile.value}');
    body['drivingLicenceType'] = body['drivingLicenceType'].toSet().toString();
    body['kycStatus'] = widget.profile[0]?['kycStatus'].toString();
    if(body['transportlicenceExpiryDate'] == '' || body['transportlicenceExpiryDate'] == null){
      body.removeWhere((key, value){
        return key == "transportlicenceExpiryDate";
      });
    }
    if(body['bloodGroupCd'] == '' || body['bloodGroupCd'] == null){
      body.removeWhere((key, value){
        return key == "bloodGroupCd";
      });
    }
      Map<String, dynamic> profileMediaObj = {
        "mediaSno":media.isNotEmpty && media[0]['mediaSno'] != null ? widget.profile[0]['media']['mediaSno'] : null,
        "containerName": "Profile",
        "deleteMediaList": [],
        "mediaList": []
      };
      profileMediaObj['mediaList'] = media;
      body['media'] = profileMediaObj;
      print('profileImage#######${profileMediaObj}');

    Map<String, dynamic> FronteMediaObj = {
      "mediaSno":licenceFrontMedia.isNotEmpty && licenceFrontMedia[0]['mediaSno'] != null ? widget.profile[0]['licenceFrontMedia']['mediaSno'] : null,
      "containerName": "LicenceFrontPage",
      "deleteMediaList": [],
      "mediaList": []
    };
    FronteMediaObj['mediaList'] = licenceFrontMedia;
    body['licenceFrontMedia'] = FronteMediaObj;
    print('frontImage#######${FronteMediaObj}');

    Map<String, dynamic> backMediaObj = {
      "mediaSno":licenceBackMedia.isNotEmpty && licenceBackMedia[0]['mediaSno'] != null ? widget.profile[0]['licenceBackMedia']['mediaSno'] : null,
      "containerName": "LicenceBackPage",
      "deleteMediaList": [],
      "mediaList": []
    };
    backMediaObj['mediaList'] = licenceBackMedia;
    body['licenceBackMedia'] = backMediaObj;
    print('backImage#######${backMediaObj}');

    print('body${body}');
    isLoading = true;
    var result = await apiService?.put("8053", "/api/update_driver", body);
    if (result != null) {
      isLoading = false;
      commonService?.presentToast('Profile updated successfully');
    }
    Navigator.pop(context, true);
  }


  getDriverBloodGroup() async {
    Map<String, dynamic> params = {'codeType': 'blood_group_cd'};
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    driverBloodList = result['data'];
    print("driverBloodList$driverBloodList");
    setState(() {});
  }

  onChangeValidate() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        isDisabled = profile.invalid;
      });
    });
  }

  getDistrict() async {
    Map<String, dynamic> params = {};
    var result = (await apiService?.get("8054", "/api/get_district", params));
    if (result != null && result['data'] != null) {
      districtList = result['data'];
      setState(() {});
    }
  }

}
