import 'dart:async';
import 'package:driver/color/colors.dart';
import 'package:driver/service/commonservice/commonservice.dart';
import 'package:get_time_ago/get_time_ago.dart';
import 'package:driver/Job/add_post.dart';
import 'package:driver/service/apiservice/apiservice.dart';
import 'package:driver/service/tokenservice/tokenservice.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:intl/intl.dart';

class JobPost extends StatefulWidget {
  final job;
  final type;
  const JobPost({Key? key, this.job, this.type}) : super(key: key);

  @override
  State<JobPost> createState() => _JobPostState();
}

class _JobPostState extends State<JobPost> {
  ApiService? apiService = ApiService();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();

  late var user = {};
  late var jobList = [];

  DateTime timeAgo = DateTime.now();
  Timer? _debounce;

  @override
  void initState() {
    user = tokenStorage?.getUser();

    super.initState();
    getPost();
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
          title: Text('Vehicle Post', style: TextStyle(color: white),),
        ),
        body: ListView(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: jobList.length < 2
                      ? ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              minimumSize: Size(0.0, 30.0)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const AddPost()),
                            );
                          },
                          icon: Icon(Icons.add, color: white,),
                          label: const Text('Add Post', style: TextStyle(color: white),),
                        )
                      : null,
                ),
              ],
            ),

            if (jobList.isEmpty)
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < jobList.length; i++)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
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
                                  backgroundImage: jobList[0]['media'] !=
                                              null &&
                                          jobList[0]['media']['mediaUrl'] !=
                                              null
                                      ? NetworkImage(
                                          "${jobList[0]['media']['mediaUrl']}")
                                      : const AssetImage('assets/profile.png')
                                          as ImageProvider,
                                  radius: 35,
                                ),
                                title: user['driverSno'] != null ? Text(
                                  '${jobList[0]['driverName']}',
                                  style: TextStyle(color: Colors.black),
                                ) : Text(
                                  '${jobList[i]['contactName']}',
                                  style: TextStyle(color: Colors.black),
                                ),
                                subtitle: Row(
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
                                    Flexible(
                                      child: Text(
                                        DateFormat('dd-MM-yyyy').format(
                                            DateTime.parse(
                                                jobList[i]['startDate'])),
                                        style: TextStyle(color: Colors.black,fontSize: 12),
                                        overflow: TextOverflow.visible,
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
                                   Flexible(
                                     child: Text(
                                        DateFormat('dd-MM-yyyy').format(
                                            DateTime.parse(
                                                jobList[i]['endDate'])),
                                        style: TextStyle(color: Colors.black,fontSize: 12),
                                       overflow: TextOverflow.visible,
                                      ),
                                   ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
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
                                  Expanded(
                                    child: Text(
                                      '${jobList[i]['userLatLong']}',
                                      style: TextStyle(color: Colors.black),
                                      overflow: TextOverflow.ellipsis, // Adds ellipsis if text overflows
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color:
                                          Colors.blue.withOpacity(0.1)),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Icon(
                                          Icons.timer_sharp,
                                          size: 18,
                                          color: Colors.blue,
                                        ),
                                      )),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: jobList[i]['postedOn'] != null
                                        ? Text(
                                      '${GetTimeAgo.parse(DateTime.parse(jobList[i]['postedOn']))}',
                                      style: TextStyle(
                                          color: Colors.black),
                                    )
                                        : Text('---'),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                          padding: EdgeInsets.only(left: 8.0,top: 10.0),
                                          child: Text('Drive Type :')),
                                      Wrap(
                                        children: [
                                          for (int j = 0;
                                          j <
                                              jobList[i]["driveTypeName"]
                                                  .length;
                                          j++) ...[
                                            Padding(
                                              padding:
                                              const EdgeInsets.all(8.0),
                                              // child: Text('Your Document Not Clear', style: TextStyle(color: Colors.black),),
                                              child: Chip(
                                                backgroundColor:
                                                Colors.grey.shade200,
                                                label: Text(
                                                    '${jobList[i]["driveTypeName"][j]}'),
                                              ),
                                            )
                                          ]
                                        ],
                                      )
                                    ],
                                  )

                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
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
                                ],
                              ),
                              SizedBox(
                                height: 15,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      goToEditJob(context, i);
                                    },
                                    child: Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Icon(
                                          Icons.edit,
                                          color: Colors.blueAccent,
                                        )),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      showAlertDialog(
                                          context, jobList[i]['jobPostSno']);
                                    },
                                    child: Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        )),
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

            // ListTile(
            //     leading: const Icon(Icons.add, color: Colors.blueAccent),
            //     title: const Text('Add Post'),
            //     onTap: () {
            //       Navigator.push(context,
            //           MaterialPageRoute(builder: (context) => const AddPost()));
            //     }
            //
            // ),
          ],
        ));
  }

  Future<dynamic> goToEditJob(BuildContext context, int i) async {
    var value = await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) =>
                AddPost(job: jobList[i], type: 'editProfile')));
    if (value != null) {
      jobList.length = 1;
      print("Valuesssssss$value");
      getPost();
      setState(() {});
    }
  }

  showAlertDialog(BuildContext context, jobPostSno) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          // <-- SEE HERE
          title: const Text('Delete Post'),
          content: SingleChildScrollView(
            child: ListBody(
              children: const <Widget>[
                Text('Are you sure want to delete Post?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('No'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () {
                goToDelete(context, jobPostSno);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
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
    Navigator.pop(context, true);
  }

  Future<void> getPost() async {
    print('object');
    Map<String, dynamic> params = {};
    if(user['driverSno'] != null){
      params['driverSno'] = user['driverSno'];
    }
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
