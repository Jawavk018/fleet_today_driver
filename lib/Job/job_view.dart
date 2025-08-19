import 'dart:async';
import 'package:driver/Job/RentSource.dart';
import 'package:driver/color/colors.dart';
import 'package:driver/service/commonservice/commonservice.dart';
import 'package:get_time_ago/get_time_ago.dart';
import 'package:driver/Job/add_post.dart';
import 'package:driver/service/apiservice/apiservice.dart';
import 'package:driver/service/tokenservice/tokenservice.dart';
import 'package:multi_select_flutter/dialog/multi_select_dialog_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:reactive_forms/reactive_forms.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:intl/intl.dart';

class JobView extends StatefulWidget {
  final job;
  final type;
  const JobView({Key? key, this.job, this.type}) : super(key: key);

  @override
  State<JobView> createState() => _JobViewState();
}

class _JobViewState extends State<JobView> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();

  TextEditingController userLatLong = TextEditingController();
  TextEditingController startDate = TextEditingController();
  TextEditingController endDate = TextEditingController();

  late var user = {};
  late var jobList = [];
  late var jobEnumList = [];
  late var fuelEnumList = [];
  late var transmissionEnumList = [];
  String sourceLocation = '';
  var source = {};

  DateTime timeAgo = DateTime.now();
  Timer? _debounce;

  final jobView = FormGroup({
    "startDate": FormControl(value: null),
    "endDate": FormControl(value: null),
    "fuelTypeCd": FormControl(value: null),
    "transmissionTypeCd": FormControl(value: null),
    "jobTypeCd": FormControl(value: null),
    "userLatLong": FormControl(value: null),
  });

  @override
  void initState() {
    user = tokenStorage?.getUser();

    super.initState();
    getFuelTypeEnum();
    // getPost();
  }

  @override
  void dispose() {
    super.dispose();
    _debounce?.cancel();
  }

  String cleanPlaceString(String place) {
    List<String> parts = place.split(',');
    List<String> filteredParts = parts.where((part) => part.trim().isNotEmpty).toList();
    return filteredParts.join(', ');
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
          title: Text('Job View',style: TextStyle(color: white)),
        ),
        body: ListView(
          children: [
            ReactiveForm(
              formGroup: jobView,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  // crossAxisAlignment: CrossAxisAlignment.end,
                  // mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: startDate,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.calendar_today),
                              labelText: "Start Date",
                              // errorText: _validate ? 'Date of Birth is required' : null,
                            ),
                            // onChanged: onChangeValidate(),
                            readOnly: true,
                            onTap: () async {
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime(3050));
                              if (pickedDate != null) {
                                print(pickedDate);
                                String formattedDate =
                                    DateFormat('dd-MM-yyyy').format(pickedDate);
                                startDate.text = formattedDate;
                                jobView.patchValue({
                                  "startDate": DateFormat('yyyy-MM-dd')
                                      .format(pickedDate)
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
                        SizedBox(width: 20.0),
                        Expanded(
                          child: TextField(
                            controller: endDate,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.calendar_today),
                              labelText: "End Date",
                              // errorText: _validate ? 'Date of Birth is required' : null,
                            ),
                            // onChanged: onChangeValidate(),
                            readOnly: true,
                            onTap: () async {
                              String dateEnd = startDate.text;
                              DateFormat inputFormat = DateFormat('dd-MM-yyyy');
                              DateTime input = inputFormat.parse(dateEnd);
                              DateTime? pickedDate = await showDatePicker(
                                  context: context,
                                  initialDate: input.add(new Duration(days: 0)),
                                  firstDate: input.add(new Duration(days: 0)),
                                  lastDate:
                                      DateTime.now().add(Duration(days: 1850)));
                              if (pickedDate != null) {
                                print(pickedDate);
                                String formattedDate =
                                    DateFormat('dd-MM-yyyy').format(pickedDate);
                                endDate.text = formattedDate;
                                jobView.patchValue({
                                  "endDate": DateFormat('yyyy-MM-dd')
                                      .format(pickedDate)
                                });
                                setState(() {
                                  // dateInput.text.isEmpty ? _validate = true : _validate = false;
                                });
                              } else {
                                print("Date is not selected");
                              }
                            },
                          ),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                  initialValue: widget.job?['fuelTypeCd'] != null
                                      ? widget.job['fuelTypeCd']
                                      : [],
                                  searchable: true,
                                  buttonIcon: Icon(Icons.arrow_drop_down),
                                  cancelText: const Text('Cancel'),
                                  dialogHeight: 200,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.black38),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  // onSelectionChanged: onChangeValidate(),
                                  items: fuelEnumList != null &&
                                      fuelEnumList.isNotEmpty
                                      ? fuelEnumList
                                      .map((dynamic e) => MultiSelectItem(
                                      e['codesDtlSno'], e['cdValue']))
                                      .toList()
                                      : [],
                                  title: Text("Fuel Type *",
                                      style: TextStyle(fontSize: 14)),
                                  onConfirm: (results) {
                                    print("results${results}");

                                    jobView.patchValue({'fuelTypeCd': results});

                                    print("profile${jobView.value}");
                                  },
                                ),
                              )
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                                  initialValue: widget.job?['transmissionTypeCd'] != null
                                      ? widget.job['transmissionTypeCd']
                                      : [],
                                  searchable: true,
                                  buttonIcon: Icon(Icons.arrow_drop_down),
                                  cancelText: const Text('Cancel'),
                                  dialogHeight: 200,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.black38),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  // onSelectionChanged: onChangeValidate(),
                                  items: transmissionEnumList != null &&
                                      transmissionEnumList.isNotEmpty
                                      ? transmissionEnumList
                                      .map((dynamic e) => MultiSelectItem(
                                      e['codesDtlSno'], e['cdValue']))
                                      .toList()
                                      : [],
                                  title: Text("Transmission Type *",
                                      style: TextStyle(fontSize: 14)),
                                  onConfirm: (results) {
                                    print("results${results}");

                                    jobView.patchValue({'transmissionTypeCd': results});

                                    print("profile${jobView.value}");
                                  },
                                ),
                              )
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: 10,
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(left: 2.0, top: 15.0),
                                child: Text(
                                  " Job Type *",
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                              Container(
                                margin: const EdgeInsets.all(2.0),
                                child: MultiSelectDialogField(
                                  initialValue: widget.job?['jobTypeCd'] != null
                                      ? widget.job['jobTypeCd']
                                      : [],
                                  searchable: true,
                                  buttonIcon: Icon(Icons.arrow_drop_down),
                                  cancelText: const Text('Cancel'),
                                  dialogHeight: 200,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.black38),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  // onSelectionChanged: onChangeValidate(),
                                  items: jobEnumList != null &&
                                          jobEnumList.isNotEmpty
                                      ? jobEnumList
                                          .map((dynamic e) => MultiSelectItem(
                                              e['codesDtlSno'], e['cdValue']))
                                          .toList()
                                      : [],
                                  title: Text("Job Type *",
                                      style: TextStyle(fontSize: 14)),
                                  onConfirm: (results) {
                                    print("results${results}");

                                    jobView.patchValue({'jobTypeCd': results});

                                    print("profile${jobView.value}");
                                  },
                                ),
                              )
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding:
                                const EdgeInsets.only(top: 28.0, left: 12.0),
                            child: TextField(
                              autofocus: false,
                              // readOnly: true,
                              controller: userLatLong,
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                           RentSource(type: 'source')),
                                );
                                print("TTTTT$result");
                                if (result != null) {
                                  source = result;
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
                                      print('sourceLocation${sourceLocation}');
                                      userLatLong.text = sourceLocation;
                                      String cleanedPlace = cleanPlaceString(result['place']);
                                      jobView.patchValue({
                                        'userLatLong': {
                                          'lat': result['lat'],
                                          'lang': result['lang'],
                                          'place': cleanedPlace
                                        }
                                      });
                                    }
                                }
                                // getCurrentSource();
                              },
                              // onChanged: onChangeValidate(),
                              decoration: InputDecoration(
                                labelText: 'Search Location',
                                border: OutlineInputBorder(),
                                hintText: "",
                              ),

                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        )
                      ],
                    ),
                    SizedBox(
                      height: 10,
                    ),
                     ElevatedButton(
                      onPressed: () {
                        getJobs(); // Add onPressed action here
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        elevation: 4, // Set elevation as per your requirement
                      ),
                      child: Text(
                        'Search',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  ],
                ),
              ),
            ),

            if (jobList.isNotEmpty)
            Column(
              children: [
                for (int i = 0; i < jobList.length; i++)
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Card(
                      color: Colors.white,
                      surfaceTintColor: Colors.transparent,
                      elevation: 2,
                      // color: Colors.black,
                      child: Padding(
                        padding: const EdgeInsets.all(0.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 10,
                            ),
                            ListTile(
                              leading: CircleAvatar(
                                backgroundImage: const AssetImage('assets/profile.png')
                                as ImageProvider,
                                radius: 35,
                              ),
                              title: jobList[i]['orgName'] != null ? Text(
                                '${jobList[i]['orgName']}',
                                style: TextStyle(color: Colors.black,fontSize: 24),
                              ) : Text(''),

                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5.0),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Container(
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                            Colors.blue.withOpacity(0.1)),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Icon(
                                            Icons.calendar_month,
                                            size: 14,
                                            color: Colors.blue,
                                          ),
                                        )),
                                    Expanded(
                                      child: Text(
                                        DateFormat('dd-MM-yyyy').format(
                                            DateTime.parse(
                                                jobList[i]['startDate'])),
                                        style: TextStyle(color: Colors.black,fontSize: 12),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10.0),
                                      child: Text('-'),
                                    ),
                                    Container(
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                            Colors.blue.withOpacity(0.1)),
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Icon(
                                            Icons.calendar_month,
                                            size: 14,
                                            color: Colors.blue,
                                          ),
                                        )),
                                    Expanded(
                                      child: Text(
                                        DateFormat('dd-MM-yyyy').format(
                                            DateTime.parse(
                                                jobList[i]['endDate'])),
                                        style: TextStyle(color: Colors.black,fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                    children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 10.0, top: 10.0),
                                      child: Row(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.blue.withOpacity(0.1)),
                                              child: Padding(
                                                padding: const EdgeInsets.all(8.0),
                                                child: Icon(
                                                  Icons.person,
                                                  size: 18,
                                                  color: Colors.blue,
                                                ),
                                              )),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10.0),
                                            child: user['driverSno'] != null ? Text(
                                              '${jobList[i]['contactName']}',
                                              style: TextStyle(color: Colors.black),
                                            ) : Text(
                                              '${jobList[i]['driverName']}',
                                              style: TextStyle(color: Colors.black),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 15.0, top: 10.0),
                                      child: Row(
                                        children: [
                                          Container(
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.blue.withOpacity(0.1)),
                                              child: Padding(
                                                padding: const EdgeInsets.all(8.0),
                                                child: Icon(
                                                  Icons.phone,
                                                  size: 14,
                                                  color: Colors.blue,
                                                ),
                                              )),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10.0),
                                            child: user['driverSno'] != null ? Text(
                                              '${jobList[i]['contactNumber']}',
                                              style: TextStyle(color: Colors.black),
                                            ) : Text(
                                              '${jobList[i]['driverNumber']}',
                                              style: TextStyle(color: Colors.black),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ]
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      Container(
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.blue.withOpacity(0.1)),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Icon(
                                              Icons.location_on_sharp,
                                              size: 14,
                                              color: Colors.blue,
                                            ),
                                          )),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10.0),
                                        child: Text(
                                          '${jobList[i]['userLatLong'].split(',')[0]}',
                                          style: TextStyle(color: Colors.black),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                          padding: EdgeInsets.all(10),
                                          child: Text('Job Type :')),
                                      Wrap(
                                          spacing:
                                          8.0, // gap between adjacent chips
                                          runSpacing: 4.0,
                                          children: [
                                            for (int j = 0;
                                            j <
                                                jobList[i]["jobTypename"]
                                                    .length;
                                            j++) ...[
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 8.0),
                                                child: Chip(
                                                    label: Text(
                                                        '${jobList[i]["jobTypename"][j]}')),
                                              ),
                                            ]
                                          ]),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                          padding: EdgeInsets.all(10),
                                          child: Text('Fuel Type :')),
                                      Wrap(
                                          spacing:
                                          8.0, // gap between adjacent chips
                                          runSpacing: 4.0,
                                          children: [
                                            for (int j = 0;
                                            j <
                                                jobList[i]["fuelTypename"]
                                                    .length;
                                            j++) ...[
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 8.0),
                                                child: Chip(
                                                    label: Text(
                                                        '${jobList[i]["fuelTypename"][j]}')),
                                              ),
                                            ]
                                          ]),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 15,),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                        padding: EdgeInsets.all(10),
                                        child: Text('Transmission Type :')),
                                    Wrap(
                                        spacing:
                                        8.0, // gap between adjacent chips
                                        runSpacing: 4.0,
                                        children: [
                                          for (int j = 0;
                                          j <
                                              jobList[i]["transmissionTypename"]
                                                  .length;
                                          j++) ...[
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 8.0),
                                              child: Chip(
                                                  label: Text(
                                                      '${jobList[i]["transmissionTypename"][j]}')),
                                            ),
                                          ]
                                        ]),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),

          ],
        ));
  }


  getFuelTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'fuel_type_cd'};
    print("params$params");
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    fuelEnumList = result['data'];
    print("jobEnumListresult$fuelEnumList");
    if (fuelEnumList != null && fuelEnumList.length > 0) {
      setState(() {
        // jobEnumList = result;
        if (widget.job != null && widget.job['fuelTypeCd'] != null) {
          jobView.patchValue({"fuelTypeCd": widget.job['fuelTypeCd']});
        }
        print(fuelEnumList);
      });
    } else {
      setState(() {
        fuelEnumList = [];
      });
    }
    getTransmissionTypeEnum();
  }

  getTransmissionTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'transmission_type_cd'};
    print("params$params");
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    transmissionEnumList = result['data'];
    print("jobEnumListresult$transmissionEnumList");
    if (transmissionEnumList != null && transmissionEnumList.length > 0) {
      setState(() {
        // jobEnumList = result;
        if (widget.job != null && widget.job['transmissionTypeCd'] != null) {
          jobView.patchValue({"transmissionTypeCd": widget.job['transmissionTypeCd']});
        }
        print(transmissionEnumList);
      });
    } else {
      setState(() {
        transmissionEnumList = [];
      });
    }
    getJobTypeEnum();
  }


  getJobTypeEnum() async {
    Map<String, dynamic> params = {'codeType': 'job_type_cd'};
    print("params$params");
    var result = (await apiService?.get("8052", "/api/get_enum_names", params));
    jobEnumList = result['data'];
    print("jobEnumListresult$jobEnumList");
    if (jobEnumList != null && jobEnumList.length > 0) {
      setState(() {
        // jobEnumList = result;
        if (widget.job != null && widget.job['jobTypeCd'] != null) {
          jobView.patchValue({"jobTypeCd": widget.job['jobTypeCd']});
        }
        print(jobEnumList);
      });
    } else {
      setState(() {
        jobEnumList = [];
      });
    }
  }

  goToDelete(BuildContext context, jobPostSno) async {
    Map<String, dynamic> param = {'jobPostSno': jobPostSno};
    print("body$param");
    dynamic result =
        await apiService?.delete("8055", "/api/delete_job_post", param);
    if (result != null) {
      print('RESULT=======$result');
      if (result['data']['isDeleted'] != null && result['data']['isDeleted']) {
        print("hiiiii");
        commonService?.presentToast('deleted Successfully');
      }
    }
  }

  getJobs() async {
    print(jobView.value);
    Map<String, dynamic> params = Map.of(jobView.value);
    params['fromDate'] = params['startDate'];
    params['toDate'] = params['endDate'];
    params['jobTypeCd'] = params['jobTypeCd'].toSet().toString();
    params['fuelTypeCd'] = params['fuelTypeCd'].toSet().toString();
    params['transmissionTypeCd'] = params['transmissionTypeCd'].toSet().toString();
    params['fromLat'] = params['userLatLong']['lat'];
    params['fromLng'] = params['userLatLong']['lang'];
    if(user['driverSno'] == null){
      params['authTypeCd'] = 167;
    }else{
      params['driverSno'] = user['driverSno'];
    }
    params['skip'] = 0;
    params['limit'] = 10;
    print('${params}');
    var result = (await apiService?.get("8055", "/api/find_job", params));
    print('TTTT$result');
    if (result != null && result?['data'] != null) {
    jobList = result['data'];
    print('$jobList');
    setState(() {});
    }else{
      commonService?.presentToast('No Vehicle in this route');
    }
  }

  Future<void> getPost() async {
    print('object');
    Map<String, dynamic> params = {};
    params['driverSno'] = user['driverSno'];
    params['activeFlag'] = true;
    params['skip'] = '0';
    params['limit'] = '10';
    params['appUserSno'] = user['appUserSno'];
    print('${params}');
    var result = (await apiService?.get("8055", "/api/get_job_post", params));
    if (result != null && result['data'] != null) {
      jobList = result['data'];
      print('$jobList');
      setState(() {});
    }
  }
}
