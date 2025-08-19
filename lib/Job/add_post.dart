import 'dart:async';
import 'package:date_format/date_format.dart';
import 'package:driver/Job/RentSource.dart';
import 'package:driver/color/colors.dart';
import 'package:driver/cropper/app_helper.dart';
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
import 'package:fluttertoast/fluttertoast.dart';
import 'package:multi_select_flutter/dialog/multi_select_dialog_field.dart';
import '../service/apiservice/apiservice.dart';
import 'package:driver/service/photoService/photoservice.dart';
import '../service/tokenservice/tokenservice.dart';

import 'dart:io';

// import 'color/colors.dart';
// import 'cropper/app_helper.dart';

class AddPost extends StatefulWidget {
  final dynamic? job;
  final userView;
  final type;
  const AddPost({Key? key, this.job,this.userView, this.type}) : super(key: key);

  @override
  State<AddPost> createState() => _AddPostState();
}

class _AddPostState extends State<AddPost> {
  ApiService? apiService = ApiService();
  MediaServices mediaServices = MediaServices();
  CommonService? commonService = CommonService();
  TokenService? tokenStorage = TokenService();

  TextEditingController userLatLong = TextEditingController();
  TextEditingController startDate = TextEditingController();
  TextEditingController endDate = TextEditingController();

  TextEditingController _dateStartController = TextEditingController();
  TextEditingController _timeStartController = TextEditingController();

  TextEditingController _dateEndController = TextEditingController();
  TextEditingController _timeEndController = TextEditingController();

  DateTime selectedStartDate = DateTime.now();
  DateTime selectedEndDate = DateTime.now();

  TimeOfDay selectedStartTime = const TimeOfDay(hour: 00, minute: 00);
  TimeOfDay selectedEndTime = const TimeOfDay(hour: 00, minute: 00);

  late String _hour, _minute, _time;

  late var user = {};
  late var jobList = [];
  late var mediaList = [];
  late var deleteMediaList = [];
  late var deleteProfileMediaList = [];
  late var driverProfile = [];

  String profileImage = '';
  late var media = [];
  late var drivingEnumList = [];
  late var jobEnumList = [];
  late var fuelList = [];
  late var job;
  late var transmissionList = [];
  late var driverBloodList = [];
  late var districtList = [];
  bool _validate = false;
  bool isLoading = false;
  bool isSameAsMob = false;
  bool isDisabled = true;
  Timer? _debounce;
  var source = {};

  late var licenceFrontMedia = [];
  late var licenceBackMedia = [];
  String licenceFrontImage = '';
  String licenceBackImage = '';
  bool isCheckController = false;
  String sourceLocation = '';
  List initialValue = [];
  List initialDriveValue = [];
  List initialFuelValue = [];
  List initialTransmissionValue = [];
  DateTime now = new DateTime.now();

  @override
  void initState() {
    user = tokenStorage?.getUser();
    print('TYPE${user}');
    job = createJobForm(user);
    jobList.add(widget.job);
    print('userView${widget.userView}');
    print("userrrr$jobList");
    print('TYPE${widget.job}');
    super.initState();
    getDriverTypeEnum();
    getFuelType();
    getTransmissionType();
    if (widget.job != null) {
      setJobValue();
      print('ARGGG${widget.job['userLatLong']}');
      sourceLocation = widget.job['userLatLong'];
      // List<String> parts = sourceLocation.split(',');
      // String result1 = parts[0].trim();
      // sourceLocation = result1;
      print('$sourceLocation');
      userLatLong.text = sourceLocation;
      job.patchValue({'userLatLong': widget.job['userLatLong']});
    }
    if(user['driverSno'] == null && user['userName'] != null){
      job.patchValue({'contactName': user['userName']});
      job.patchValue({'contactNumber': user['mobileNumber']});
    }
  }

  FormGroup createJobForm(user) {
    return FormGroup({
      "driverSno": FormControl(value: null),
      "roleCd": FormControl(value: null),
      "jobPostSno": FormControl(value: null),
      "startDate": FormControl(value: null, validators: [Validators.required]),
      "endDate": FormControl(value: null, validators: [Validators.required]),
      "driveTypeCd":
          FormControl(value: null, validators: [Validators.required]),
      "jobTypeCd": FormControl(value: null, validators: [Validators.required]),
      "fuelTypeCd": FormControl(value: null, validators: [Validators.required]),
      "transmissionTypeCd":
          FormControl(value: null, validators: [Validators.required]),
      "userLatLong":
          FormControl(value: null, validators: [Validators.required]),
      "contactName": FormControl(
          value: null,
          validators: user['driverSno'] == null ? [Validators.required] : []),
      "contactNumber": FormControl(
          value: null,
          validators: user['driverSno'] == null ? [Validators.required] : []),
      "lat": FormControl(value: null),
      "lng": FormControl(value: null),
      "distance": FormControl(value: null),
      "activeFlag": FormControl(value: true),
      "description": FormControl(value: null),
    });
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(
          color: white, //change your color here
        ),
        title: Text(
          'Add Post',
          style: TextStyle(color: white),
        ),
      ),
      body: ListView(
        children: [
          ReactiveForm(
              formGroup: job,
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 25,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  _selectStartDate(context);
                                },
                                onFocusChange: (value) {
                                  selectedStartDate = value as DateTime;
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: TextField(
                                    // onChanged: onChangeValidate(),
                                    enabled: false,
                                    keyboardType: TextInputType.text,
                                    controller: _dateStartController,
                                    decoration: InputDecoration(
                                      prefixIcon:
                                          Icon(Icons.date_range_rounded),
                                      border: OutlineInputBorder(),
                                      labelText: 'Start Date *',
                                      // errorText: _dateStartController.text.isEmpty?'Given Date is required':null
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  _selectStartTime(context);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: TextField(
                                    // onChanged: onChangeValidate(),
                                    enabled: false,
                                    keyboardType: TextInputType.text,
                                    controller: _timeStartController,
                                    decoration: InputDecoration(
                                      prefixIcon: Icon(Icons.av_timer_sharp),
                                      border: OutlineInputBorder(),
                                      labelText: 'Start Time *',
                                      // errorText: _timeStartController.text.isEmpty?'Given Time is required':null
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10.0),
                        _dateStartController.text.isNotEmpty &&
                                _timeStartController.text.isNotEmpty
                            ? Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        _selectEndDate(context);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: TextField(
                                          // onChanged: onChangeValidate(),
                                          enabled: false,
                                          keyboardType: TextInputType.text,
                                          controller: _dateEndController,
                                          decoration: InputDecoration(
                                            prefixIcon:
                                                Icon(Icons.date_range_rounded),
                                            border: OutlineInputBorder(),
                                            labelText: 'End Date *',
                                            // errorText: _dateEndController.text.isEmpty?'Due Date is required':null
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () {
                                        _selectEndTime(context);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: TextField(
                                          // onChanged: onChangeValidate(),
                                          enabled: false,
                                          keyboardType: TextInputType.text,
                                          controller: _timeEndController,
                                          decoration: InputDecoration(
                                            prefixIcon:
                                                Icon(Icons.av_timer_sharp),
                                            border: OutlineInputBorder(),
                                            labelText: 'End Time *',
                                            // errorText: _timeEndController.text.isEmpty?'Due Time is required':null
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Container(),
                        // Expanded(
                        //   child: Row(
                        //     children: [
                        //
                        //     ],
                        //   ),
                        //   // child: TextField(
                        //   //   controller: endDate,
                        //   //   decoration: const InputDecoration(
                        //   //     border: OutlineInputBorder(),
                        //   //     prefixIcon: Icon(Icons.calendar_today),
                        //   //     labelText: "End Date",
                        //   //     // errorText: _validate ? 'Date of Birth is required' : null,
                        //   //   ),
                        //   //   onChanged: onChangeValidate(),
                        //   //   readOnly: true,
                        //   //   onTap: () async {
                        //   //     String dateEnd = startDate.text;
                        //   //     DateFormat inputFormat = DateFormat('dd-MM-yyyy');
                        //   //     DateTime input = inputFormat.parse(dateEnd);
                        //   //     DateTime? pickedDate = await showDatePicker(
                        //   //         context: context,
                        //   //         initialDate: input.add(new Duration(days: 1)),
                        //   //         firstDate: input.add(new Duration(days: 1)),
                        //   //         lastDate: DateTime.now().add(Duration(days:1850)));
                        //   //     if (pickedDate != null) {
                        //   //       print(pickedDate);
                        //   //       String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
                        //   //       endDate.text = formattedDate;
                        //   //       job.patchValue({
                        //   //         "endDate":
                        //   //         DateFormat('yyyy-MM-dd').format(pickedDate)
                        //   //       });
                        //   //       setState(() {
                        //   //         // dateInput.text.isEmpty ? _validate = true : _validate = false;
                        //   //       });
                        //   //     } else {
                        //   //       print("Date is not selected");
                        //   //     }
                        //   //   },
                        //   // ),
                        // )
                      ],
                    ),
                    SizedBox(
                      height: 25,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 2.0, top: 15.0),
                          child: Text(
                            " Drive Type *",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.all(2.0),
                          child: user['driverSno'] != null
                              ? MultiSelectDialogField(
                                  searchable: true,
                                  buttonIcon: Icon(Icons.arrow_drop_down),
                                  cancelText: const Text('Cancel'),
                                  initialValue: initialDriveValue,
                                  // initialValue: widget.job?['driveTypeCd'] != null ? widget.job['driveTypeCd']:[],
                                  dialogHeight: 100,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.black12),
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
                                  title: Text("Driving Type *",
                                      style: TextStyle(fontSize: 14)),
                                  onConfirm: (results) {
                                    print("results${results}");
                                    job.patchValue(
                                        {'driveTypeCd': results});
                                    print("profilessss${job.value}");
                                    getJobTypeEnum();
                                    clearJob();
                                  },
                                )
                              :  ReactiveDropdownField<dynamic>(
                            formControlName: 'driveTypeCd',
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              labelText: 'Drive Type',
                            ),
                            validationMessages: {
                              ValidationMessage.required: (error) {
                                return "Please select Drive Type";
                              }
                            },

                            items: drivingEnumList
                                .map((e) => DropdownMenuItem(
                              value: e['codesDtlSno'].toString(),
                              child: Text(e['cdValue'].toString()),
                            ))
                                .toList(),
                            onChanged: (results) {
                              getJobTypeEnum();
                              print('results$results');
                              job.patchValue(results);
                              setState(() {
                                print('results$results');
                              });
                            },

                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 2.0, top: 15.0),
                          child: job.value['driveTypeCd'] != null
                              ? Text(
                                  " Job Type *",
                                  style: TextStyle(fontSize: 16),
                                )
                              : Text(''),
                        ),
                        job.value['driveTypeCd'] != null
                            ? Container(
                                margin: const EdgeInsets.all(2.0),
                                child: user['driverSno'] != null
                                    ? MultiSelectDialogField(
                                        initialValue: initialValue,
                                        searchable: true,
                                        buttonIcon: Icon(Icons.arrow_drop_down),
                                        cancelText: const Text('Cancel'),
                                        dialogHeight: 200,
                                        decoration: BoxDecoration(
                                          border:
                                              Border.all(color: Colors.black12),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                        onSelectionChanged: onChangeValidate(),
                                        items: jobEnumList != null &&
                                                jobEnumList.isNotEmpty
                                            ? jobEnumList
                                                .map((dynamic e) =>
                                                    MultiSelectItem(
                                                        e['codesDtlSno'],
                                                        e['cdValue']))
                                                .toList()
                                            : [],
                                        title: Text("Job Type *",
                                            style: TextStyle(fontSize: 14)),
                                        onConfirm: (results) {
                                          print("results${results}");

                                          job.patchValue(
                                              {'jobTypeCd': results});

                                          print("profile${job.value}");
                                        },
                                      )
                                    :  ReactiveDropdownField<dynamic>(
                                  formControlName: 'jobTypeCd',

                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    labelText: 'Job Type',
                                  ),
                                  validationMessages: {
                                    ValidationMessage.required: (error) {
                                      return "Please select Job Type";
                                    }
                                  },
                                  items: jobEnumList
                                      .map((e) => DropdownMenuItem(
                                    value: e['codesDtlSno'].toString(),
                                    child: Text(e['cdValue'].toString()),
                                  ))
                                      .toList(),
                                ),
                              )
                            : Container(),
                        SizedBox(
                          height: 15,
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 2.0, top: 15.0),
                          child: Text(
                            " Fuel Type *",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.all(2.0),
                          child: MultiSelectDialogField(
                            initialValue: initialFuelValue,
                            searchable: true,
                            buttonIcon: Icon(Icons.arrow_drop_down),
                            cancelText: const Text('Cancel'),
                            dialogHeight: 200,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black12),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            onSelectionChanged: onChangeValidate(),
                            items: fuelList != null && fuelList.isNotEmpty
                                ? fuelList
                                    .map((dynamic e) => MultiSelectItem(
                                        e['codesDtlSno'], e['cdValue']))
                                    .toList()
                                : [],
                            title: Text("Fuel Type *",
                                style: TextStyle(fontSize: 14)),
                            onConfirm: (results) {
                              print("results${results}");

                              job.patchValue({'fuelTypeCd': results});

                              print("profile${job.value}");
                            },
                          ),
                        ),

                        SizedBox(
                          height: 15,
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 2.0, top: 15.0),
                          child: Text(
                            " Transmission Type *",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.all(2.0),
                          child: MultiSelectDialogField(
                            initialValue: initialTransmissionValue,
                            searchable: true,
                            buttonIcon: Icon(Icons.arrow_drop_down),
                            cancelText: const Text('Cancel'),
                            dialogHeight: 200,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black12),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            onSelectionChanged: onChangeValidate(),
                            items: transmissionList != null &&
                                    transmissionList.isNotEmpty
                                ? transmissionList
                                    .map((dynamic e) => MultiSelectItem(
                                        e['codesDtlSno'], e['cdValue']))
                                    .toList()
                                : [],
                            title: Text("Transmission Type *",
                                style: TextStyle(fontSize: 14)),
                            onConfirm: (results) {
                              print("results${results}");

                              job.patchValue({'transmissionTypeCd': results});

                              print("profile${job.value}");
                            },
                          ),
                        ),

                        SizedBox(
                          height: 20,
                        ),
                        const Padding(
                          padding: EdgeInsets.all(10),
                          child: Text("Location Details",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w500)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: TextField(
                            autofocus: false,
                            // readOnly: true,
                            controller: userLatLong,
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => RentSource(
                                        type: widget.job != null
                                            ? widget.job['userLocation']
                                            : 'source')),
                              );
                              print("TTTTT$result");
                              if (result != null) {
                                source = result;
                                // sourcePlace.text = result['place'];
                                print('${result['place']}');
                                sourceLocation = result['place'];
                                List<String> parts = sourceLocation
                                    .split(',')
                                    .map((part) => part.trim())
                                    .where((part) => part.isNotEmpty)
                                    .toList();
                                sourceLocation = parts.join(', ');

                                print('$sourceLocation');
                                userLatLong.text = sourceLocation;
                                String cleanedPlace =
                                    cleanPlaceString(result['place']);
                                job.patchValue({
                                  'userLatLong': {
                                    'lat': result['lat'],
                                    'lang': result['lang'],
                                    'place': cleanedPlace
                                  }
                                });
                                // job.patchValue(
                                //     {'userLatLong': result});
                              }

                              // getCurrentSource();
                            },
                            onChanged: onChangeValidate(),
                            decoration: InputDecoration(
                              labelText: 'Search Location',
                              border: OutlineInputBorder(),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                                borderSide: BorderSide(
                                  color: Colors
                                      .black12, // Border color when enabled
                                ),
                              ),
                              hintText: "",
                            ),
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        user['driverSno'] == null
                            ? Column(
                                children: [
                                  SizedBox(
                                    height: 15,
                                  ),
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3.0, vertical: 10.0),
                                    child: ReactiveTextField(
                                      formControlName: 'contactName',
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                        ),
                                        prefixIcon: Icon(Icons.person),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: const BorderSide(
                                              color: Colors.red),
                                          borderRadius:
                                              BorderRadius.all(Radius.zero),
                                        ),
                                        errorStyle:
                                            TextStyle(color: Colors.red),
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
                                  SizedBox(
                                    height: 15,
                                  ),
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3.0, vertical: 10.0),
                                    child: ReactiveTextField(
                                      formControlName: 'contactNumber',
                                      keyboardType: TextInputType
                                          .number, // Set the keyboard type to number
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors
                                                .black12, // Change border color to black
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(8),
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors
                                                .black12, // Border color when enabled
                                          ),
                                        ),
                                        prefixIcon: Icon(Icons.phone_android),
                                        errorBorder: OutlineInputBorder(
                                          borderSide: const BorderSide(
                                              color: Colors.red),
                                          borderRadius:
                                              BorderRadius.all(Radius.zero),
                                        ),
                                        errorStyle:
                                            TextStyle(color: Colors.red),
                                        label: Text("Number *"),
                                      ),
                                      onChanged: onChangeValidate(),
                                      validationMessages: {
                                        ValidationMessage.required: (error) {
                                          return "Number is required";
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              )
                            : Container(),
                        SizedBox(
                          height: 15,
                        ),
                        // Padding(
                        //   padding: const EdgeInsets.all(10.0),
                        //   child: Text('Add Km', style:
                        //   TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        // ),
                        Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 3.0, vertical: 10.0),
                          child: ReactiveTextField(
                            formControlName: 'distance',
                            keyboardType: TextInputType
                                .number, // Set the keyboard type to number
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                                borderSide: BorderSide(
                                  color: Colors
                                      .black12, // Change border color to black
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                                borderSide: BorderSide(
                                  color: Colors
                                      .black12, // Border color when enabled
                                ),
                              ),
                              prefixIcon: Icon(Icons.drive_eta_sharp),
                              errorBorder: OutlineInputBorder(
                                borderSide: const BorderSide(color: Colors.red),
                                borderRadius: BorderRadius.all(Radius.zero),
                              ),
                              errorStyle: TextStyle(color: Colors.red),
                              label: Text("Add Km"),
                            ),
                            // onChanged: onChangeValidate(),
                            // validationMessages: {
                            //   ValidationMessage.required: (error) {
                            //     return "Whatsapp Number is required";
                            //   }
                            // },
                          ),
                        ),
                        SizedBox(
                          height: 25,
                        ),
                        Container(
                          margin: const EdgeInsets.all(2.0),
                          child: ReactiveTextField(
                            formControlName: 'description',
                            keyboardType: TextInputType.multiline,
                            maxLines: 2,
                            // maxLength: 1000,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                                borderSide: BorderSide(
                                  color: Colors
                                      .black12, // Change border color to black
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                                borderSide: BorderSide(
                                  color: Colors
                                      .black12, // Border color when enabled
                                ),
                              ),
                              // prefixIcon: Icon(Icons.home),
                              errorBorder: OutlineInputBorder(
                                borderSide: const BorderSide(color: Colors.red),
                                borderRadius: BorderRadius.all(Radius.zero),
                              ),
                              errorStyle: TextStyle(color: Colors.red),
                              label: Text("Description"),
                            ),
                            // onChanged: onChangeValidate(),
                            // validationMessages: {
                            //   ValidationMessage.required: (error) {
                            //     return "Address is required";
                            //   }
                            // },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 25,
                    ),
                    SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: isDisabled
                                ? Colors.yellow
                                : Colors.orangeAccent),
                        onPressed: () {
                          if (isLoading == false) {
                            job.value['jobPostSno'] == null
                                ? isDisabled
                                    ? null
                                    : goToAddPost()
                                : isDisabled
                                    ? null
                                    : goToEditPost();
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
                              child: Text(
                                  job.value['jobPostSno'] == null
                                      ? "Add Post"
                                      : "Update Post",
                                  style: const TextStyle(
                                      fontSize: 16, color: white)),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Future<Null> _selectStartDate(BuildContext context) async {
    // print(projectList[0]);
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    DateTime input = DateTime.now();
    // DateTime input = projectList[0]['startDate'] != null
    //     ? formatter.parse(projectList[0]['startDate'])
    //     : DateTime.now();

    // DateTime EndDate = widget.job != null
    //     ? formatter.parse(widget.job['endDate'])
    //     : DateTime.now();

    selectedStartDate = input.add(const Duration(days: 0));
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: selectedStartDate,
        initialDatePickerMode: DatePickerMode.day,
        firstDate: input.add(const Duration(days: 0)),
        lastDate: DateTime.now().add(Duration(days: 2850)));
    if (picked != null) {
      setState(() {
        selectedStartDate = picked;
        _dateStartController.text =
            DateFormat('dd-MM-yyyy').format(selectedStartDate);
        var startDate = DateTime(
                selectedStartDate.year,
                selectedStartDate.month,
                selectedStartDate.day,
                selectedStartTime.hour,
                selectedStartTime.minute)
            .toString();
        job.patchValue({"startDate": startDate});
      });
    }
  }

  Future<Null> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedStartTime,
    );
    if (picked != null) {
      selectedStartTime = picked;
      _hour = selectedStartTime.hour.toString();
      _minute = selectedStartTime.minute.toString();
      _time = _hour + ' : ' + _minute;
      _timeStartController.text = _time;
      _timeStartController.text = formatDate(
          DateTime(
              2019, 08, 1, selectedStartTime.hour, selectedStartTime.minute),
          [hh, ':', nn, " ", am]).toString();

      int startTimeInt = (selectedStartDate.hour +
              selectedStartDate.month +
              selectedStartDate.day +
              selectedStartTime.hour * 60 +
              selectedStartTime.minute) *
          60;
      int EndTimeInt = (selectedEndDate.hour +
              selectedEndDate.month +
              selectedEndDate.day +
              selectedEndTime.hour * 60 +
              selectedEndTime.minute) *
          60;

      if (selectedStartDate == selectedEndDate && startTimeInt > EndTimeInt) {
        _timeEndController.text = '';
      } else {
        _timeEndController.text;
      }

      var startDate = DateTime(
              selectedStartDate.year,
              selectedStartDate.month,
              selectedStartDate.day,
              selectedStartTime.hour,
              selectedStartTime.minute)
          .toString();
      job.patchValue({"startDate": startDate});
      // print(selectedStartTime.hour);
      setState(() {});
    }
  }

  String cleanPlaceString(String place) {
    List<String> parts = place.split(',');
    List<String> filteredParts =
        parts.where((part) => part.trim().isNotEmpty).toList();
    return filteredParts.join(', ');
  }

  Future<Null> _selectEndDate(BuildContext context) async {
    String dateTime = _dateStartController.text;
    DateFormat inputFormat = DateFormat('dd-MM-yyyy');
    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    DateTime input = inputFormat.parse(dateTime);
    // DateTime EndDate = widget.job != null
    //     ? formatter.parse(widget.job['endDate'])
    //     : DateTime.now();
    print('EndDate$input');
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: input.add(const Duration(days: 0)),
        initialDatePickerMode: DatePickerMode.day,
        firstDate: input.add(const Duration(days: 0)),
        lastDate: DateTime.now().add(Duration(days: 2850)));
    if (picked != null) {
      setState(() {
        selectedEndDate = picked;
        _dateEndController.text =
            DateFormat('dd-MM-yyyy').format(selectedEndDate);
        var endDate = DateTime(
                selectedEndDate.year,
                selectedEndDate.month,
                selectedEndDate.day,
                selectedEndTime.hour,
                selectedEndTime.minute)
            .toString();
        job.patchValue({"endDate": endDate});
        // _timeEndController.text = '';
      });
    }
  }

  Future<Null> _selectEndTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedStartTime,
    );
    if (picked != null) {
      setState(() {
        selectedEndTime = picked;
        _hour = selectedEndTime.hour.toString();
        _minute = selectedEndTime.minute.toString();
        _time = _hour + ' : ' + _minute;
        _timeEndController.text = _time;
        _timeEndController.text = formatDate(
            DateTime(2019, 08, 1, selectedEndTime.hour, selectedEndTime.minute),
            [hh, ':', nn, " ", am]).toString();

        int startTimeInt = (selectedStartDate.hour +
                selectedStartDate.month +
                selectedStartDate.day +
                selectedStartTime.hour * 60 +
                selectedStartTime.minute) *
            60;
        int EndTimeInt = (selectedEndDate.hour +
                selectedEndDate.month +
                selectedEndDate.day +
                selectedEndTime.hour * 60 +
                selectedEndTime.minute) *
            60;
        // if(widget.job != null){
        //   DateTime dateTime = DateTime.parse(selectedStartDate);
        // }
        if (selectedStartDate == selectedEndDate && startTimeInt > EndTimeInt) {
          _timeEndController.text = '';
          Fluttertoast.showToast(
              msg: 'Please select Valid Time',
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              timeInSecForIosWeb: 1,
              backgroundColor: Colors.black,
              textColor: Colors.yellow);
        } else {
          _timeEndController.text;
        }
        var endDate = DateTime(
                selectedEndDate.year,
                selectedEndDate.month,
                selectedEndDate.day,
                selectedEndTime.hour,
                selectedEndTime.minute)
            .toString();
        job.patchValue({"endDate": endDate});
      });
    }
  }

  getDriverTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'drive_type_cd'};
    print("params$params");
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    drivingEnumList = result['data'];
    print("drivingEnumListresult$drivingEnumList");
    if (drivingEnumList != null && drivingEnumList.length > 0) {
      setState(() {
        print('hdhhdhd${widget.job}');
        // drivingEnumList = result;
        if (widget.job != null && widget.job['driveTypeCd'] != null) {
          if (user['driverSno'] == null) {
            job.patchValue({"driveTypeCd": widget.job['driveTypeCd'][0].toString()});
            // job.control('driveTypeCd').updateValue(widget.job!['driveTypeCd'].toString());
          }else{
            print('jajdh');
            job.patchValue({
              "driveTypeCd":widget.job?['driveTypeCd'],
            });
          }
        }else{
          return;
        }
        getJobTypeEnum();
        print('drivingEnumList${widget.job['driveTypeCd']}');
      });
    } else {
      setState(() {
        drivingEnumList = [];
      });
    }
  }

  getJobTypeEnum() async {
    print('hsh');
    Map<String, dynamic> params = {};
    if (user['driverSno'] == null) {
      params['filter1'] = '{${job
          .control("driveTypeCd")
          .value}}';
      params['codeType'] = 'job_type_cd';
    } else {
      params['codeType'] = 'job_type_cd';
      params['filter1'] = job.value["driveTypeCd"]
          .toString()
          .replaceAll('[', '{')
          .replaceAll(']', '}');
    }
    print("params$params");
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    print('hsh$result');
    if (result != null && result['data'] != null) {
      jobEnumList = result['data'];

      if (widget.job != null && widget.job['jobTypeCd'] != null) {
        print('GGGG${widget.job['jobTypeCd']}');
        setState(() {
          if (user['driverSno'] == null) {
            // job.patchValue({"jobTypeCd": widget.job['jobTypeCd'].toString()});
            job.control('jobTypeCd').updateValue(widget.job['jobTypeCd'][0].toString());
          }else{
            job.patchValue({"jobTypeCd": widget.job['jobTypeCd']});
          }
        });
      }
    } else {
      jobEnumList = [];
    }
    jobEnumList = result?['data'];

    // if (widget.job != null && jobEnumList.isNotEmpty) {
    //   setJobValue();
    // }
  }

  getFuelType() async {
    print("jawahar${job.value["fuelTypeCd"]}");
    Map<String, dynamic> params = {'codeType': 'fuel_type_cd'};
    print("params$params");
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    fuelList = result?['data'];
    print("fuelList$fuelList");
    if (fuelList != null && fuelList.length > 0) {
      setState(() {
        // jobEnumList = result;
        if (widget.job != null && widget.job['fuelTypeCd'] != null) {
          job.patchValue({"fuelTypeCd": widget.job['fuelTypeCd']});
        }
        print(fuelList);
      });
    } else {
      setState(() {
        fuelList = [];
      });
    }
    // if (widget.job != null && jobEnumList.isNotEmpty) {
    //   setJobValue();
    // }
  }

  getTransmissionType() async {
    print("jawahar${job.value["transmissionTypeCd"]}");
    Map<String, dynamic> params = {'codeType': 'transmission_type_cd'};
    print("params$params");
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    transmissionList = result?['data'];
    print("transmissonList$transmissionList");
    if (transmissionList != null && transmissionList.length > 0) {
      setState(() {
        // jobEnumList = result;
        if (widget.job != null && widget.job['transmissionTypeCd'] != null) {
          job.patchValue({"transmissionList": widget.job['transmissionList']});
        }
        print(fuelList);
      });
    } else {
      setState(() {
        fuelList = [];
      });
    }
    // if (widget.job != null && jobEnumList.isNotEmpty) {
    //   setJobValue();
    // }
  }

  setJobValue() {
    // String driveTypeCd = widget.job?['driveTypeCd'][0];
    job.patchValue({
      "jobPostSno": widget.job?['jobPostSno'],
      "startDate": widget.job?['startDate'],
      "endDate": widget.job?['endDate'],
      "fuelTypeCd": widget.job?['fuelTypeCd'],
      "transmissionTypeCd": widget.job?['transmissionTypeCd'],
      "userLatLong": widget.job?['userLatLong'],
      "lat": widget.job?['lat'],
      "lng": widget.job?['lng'],
      "distance": widget.job?['distance'].toString() != null
          ? (widget.job?['distance'].toString())
          : '',
      "activeFlag": widget.job?['activeFlag'],
      "description": widget.job?['description'] != null
          ? (widget.job?['description'].toString())
          : '',
    });
    print('profileaa${job}');
    // job.control('driveTypeCd').value = widget.job?['driveTypeCd']?.first.toString();
    initialFuelValue = widget.job?['fuelTypeCd'];
    initialTransmissionValue = widget.job?['transmissionTypeCd'];
    if (widget.job?['startDate'] != null) {
      _dateStartController.text = DateFormat('dd-MM-yyyy')
          .format(DateTime.parse(widget.job?['startDate']));
      _timeStartController.text =
          DateFormat('h:mm a').format(DateTime.parse(widget.job?['startDate']));
    }
    if (user['driverSno'] == null) {
     print('SSS${widget.job?['driveTypeCd'][0]}');
      job.patchValue({
        "contactName": widget.job?['contactName'],
        "contactNumber": widget.job?['contactNumber'],
        "driveTypeCd": widget.job?['driveTypeCd'],
        "jobTypeCd": widget.job?['jobTypeCd'],
      });
      print('objectss${widget.job}');
    }else{
      print('objectss');
      job.patchValue({
        "driveTypeCd": widget.job?['driveTypeCd'],
        "jobTypeCd": widget.job?['jobTypeCd'],
      });
      initialDriveValue = widget.job?['driveTypeCd'];
      initialValue = widget.job?['jobTypeCd'];
    }
    if (widget.job?['endDate'] != null) {
      _dateEndController.text = DateFormat('dd-MM-yyyy')
          .format(DateTime.parse(widget.job?['endDate']));
      _timeEndController.text =
          DateFormat('h:mm a').format(DateTime.parse(widget.job?['endDate']));
    }
    print('profileDate${widget.job}');
    print('profile${job}');
    setState(() {});
  }

  Future<void> goToAddPost() async {
    Map<String, dynamic> body = Map.of(job.value);
    print('body${job.value['userLatLong']}');
    if(user['driverSno'] == null){
      body['jobTypeCd'] = '{${body['jobTypeCd'].toString()}}';
      body['driveTypeCd'] = '{${body['driveTypeCd'].toString()}}';
    }else{
      body['driveTypeCd'] = body['driveTypeCd'].toSet().toString();
      body['jobTypeCd'] = body['jobTypeCd'].toSet().toString();
    }
    body['fuelTypeCd'] = body['fuelTypeCd'].toSet().toString();
    body['transmissionTypeCd'] = body['transmissionTypeCd'].toSet().toString();
    body['lat'] = body['userLatLong']?['lat'];
    body['lng'] = body['userLatLong']?['lang'];
    if (user['driverSno'] != null) {
      body['driverSno'] = user['driverSno'];
    } else {
      body['authTypeCd'] = 167;
    }
    // body['driverSno'] = user['driverSno'];
    body['appUserSno'] = user['appUserSno'];
    body['roleCd'] = user['roleCd'];
    body['postedOn'] = 'Asia/Kolkata';
    print('body${body}');
    isLoading = true;
    var result = await apiService?.post("8055", "/api/insert_job_post", body);
    if (result != null && result['data'] != null) {
      isLoading = false;
      commonService?.presentToast('Saved Successfully');
    } else {}
    Navigator.pop(context, true);
  }

  goToEditPost() async {
    Map<String, dynamic> body = Map.of(job.value);
    if(user['driverSno'] == null){
      body['jobTypeCd'] = '{${body['jobTypeCd'].toString()}}';
      body['driveTypeCd'] = '{${body['driveTypeCd'].toString()}}';
    }else{
      body['driveTypeCd'] = body['driveTypeCd'].toSet().toString();
      body['jobTypeCd'] = body['jobTypeCd'].toSet().toString();
    }
    body['fuelTypeCd'] = body['fuelTypeCd'].toSet().toString();
    body['transmissionTypeCd'] = body['transmissionTypeCd'].toSet().toString();
    if (user['driverSno'] != null) {
      body['driverSno'] = user['driverSno'];
    } else {
      body['authTypeCd'] = 167;
    }
    if (job.value['userLatLong'].runtimeType != String) {
      print('73747');
      body['userLatLong'] = body['userLatLong'];
      body['lat'] = body['userLatLong']['lat'];
      body['lng'] = body['userLatLong']['lang'];
    } else {
      body['userLatLong'] = widget.job['userLocation'];
      body['lat'] = widget.job['userLocation']['lat'];
      body['lng'] = widget.job['userLocation']['lang'];
    }

    print('body${body}');
    isLoading = true;
    var result = await apiService?.put("8055", "/api/update_job_post", body);
    if (result != null) {
      isLoading = false;
      commonService?.presentToast('Profile updated successfully');
    }
    Navigator.pop(context, true);
  }

  checkTextController() async {
    if (userLatLong.text.isNotEmpty) {
      isCheckController = true;
    }
  }

  clearJob() {
    // job.patchValue({
    //   "jobTypeCd" == []
    // });
    // widget.job['jobTypeCd'] == '';
  }

  onChangeValidate() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      // print("yyyyy${job.invalid}");
      setState(() {
        isDisabled = job.invalid;
        checkTextController();
        // print("Jobbbb$isDisabled");
      });
    });
  }
}
