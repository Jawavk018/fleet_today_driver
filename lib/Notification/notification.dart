import 'package:driver/Notification/notification_provider.dart';
import 'package:driver/color/colors.dart';
import 'package:driver/service/apiservice/apiservice.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../service/tokenservice/tokenservice.dart';


class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  ApiService apiService=ApiService();
  TokenService? tokenStorage = TokenService();
  var user={};
  List notificationList=[];
@override
  void initState() {
    // TODO: implement initState
    super.initState();
    user = tokenStorage?.getUser();
print("user$user");
    Provider.of<NotificationProvider>(context,listen: false).getNotification();
}

  // void main() {
  //   runApp(
  //     ChangeNotifierProvider(
  //       create: (context) => MyModel(),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: white.withOpacity(0.9),
      appBar: AppBar(
        backgroundColor: primary,
        iconTheme: const IconThemeData(
          color: white, //change your color here
        ),
        title: const Text("Notification", style: TextStyle(color: white),),
      ),
      body: ListView.builder(
      itemCount: Provider.of<NotificationProvider>(context).notificationList.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 4),
          child: GestureDetector(
            onTap: ()  {
             markAsReadNotification(index);
            },
            child: Card(
              color: Provider.of<NotificationProvider>(context).notificationList[index]['notificationStatusCd'] == 117 ? Colors.white10 : Colors.white,
              child:Padding(
                padding: EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      title: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                         children: <Widget>[
                         Padding(
                           padding: const EdgeInsets.all(4.0),
                           child: Text('${Provider.of<NotificationProvider>(context).notificationList[index]['title']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black54), ),
                         ),
                           Padding(
                             padding: const EdgeInsets.all(4.0),
                             child: Text('${Provider.of<NotificationProvider>(context).notificationList[index]['message']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black45), ),
                           )
                         ]),
                      trailing: Provider.of<NotificationProvider>(context).notificationList[index]['createdOn'] != null ? Text('${DateFormat('dd-MM-yyyy HH:mm a').format(DateTime.parse(Provider.of<NotificationProvider>(context).notificationList[index]['createdOn']))}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black45), ) : Text(''),
                    ),
                    // Padding(
                    //   padding: EdgeInsets.all(4.0),
                    //   child: Text('${Provider.of<NotificationProvider>(context).notificationList[index]['title']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black54), ),
                    // ),
                    // Padding(
                    //   padding: EdgeInsets.symmetric(vertical:4, horizontal: 4),
                    //   child: Text('${Provider.of<NotificationProvider>(context).notificationList[index]['message']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black45), ),
                    // ),
                    Provider.of<NotificationProvider>(context).notificationList[index]['actionId']==5?Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: ElevatedButton(onPressed: (){
                            setState(() => {});
                            goToAccept(index,context);
                          },
                              child: Text('Accept',
                                  style: TextStyle(fontSize: 14, color: Colors.white)),
                              style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.all<Color>(Colors.green),
                              )
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: ElevatedButton(onPressed: () {
                            goToReject(index);
                          },
                              style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.all<Color>(Colors.red),
                              ),
                              child: Text('Reject',
                                  style: TextStyle(fontSize: 14, color: Colors.white))
                          ),
                        )
                      ],
                    ):Container()
                  ],
                ),
              ),
            ),
          ),
        );
      },)
      ,
    );
  }

  // getNotification()async{
  //   Map<String,dynamic> params={"appUserSno":user['appUserSno'],"activeFlag":true};
  //   var result=await apiService?.get("8056", "/api/get_notification", params);
  //   notificationList=result['data'];
  //   print("result$result");
  //   setState(() {});
  // }

  markAsReadNotification(index) async {
    Map<String, dynamic> params = {};
    params['notificationSno'] = Provider.of<NotificationProvider>(context,listen: false).notificationList[index]['notificationSno'];
    var result = await apiService?.put("8056","/api/update_notification",params);
    print("resultStatus$result");
    if(result!=null && result['data']!=null){
      Provider.of<NotificationProvider>(context,listen: false).getNotification();
    }else{

    }
    setState(() {});
  }

  Future<void> goToAccept(index,BuildContext context) async{
    Map<String,dynamic> body={'notificationSno':Provider.of<NotificationProvider>(context,listen: false).notificationList[index]['notificationSno'],
      "toId":Provider.of<NotificationProvider>(context,listen: false).notificationList[index]['fromId'],
      "driverSno":user['driverSno'],"appUserSno":user['appUserSno'],
      "title":"Accepted","acceptStatusCd":122,"message":"${user['driverDtl']['driverName']} accept your request",
      "createdOn": 'Asia/Kolkata'};
    print('bodyyyyy$body');
    var result=await apiService?.put("8055", "/api/update_driver_accept_status", body);
    // notificationList=result['data'];
    print("resultStatus$result");
    Provider.of<NotificationProvider>(context,listen: false).getNotification();
    setState(() {});
  }

  goToReject(index) async{
    Map<String,dynamic> body={'notificationSno':Provider.of<NotificationProvider>(context,listen: false).notificationList[index]['notificationSno'],"toId":Provider.of<NotificationProvider>(context,listen: false).notificationList[index]['fromId'],
      "driverSno":user['driverSno'],"appUserSno":user['appUserSno'],
      "title":"Rejected","acceptStatusCd":123,"message":"${user['driverDtl']['driverName']} reject your request",
      "createdOn":'Asia/Kolkata'};
    var result=await apiService?.put("8055", "/api/update_driver_accept_status", body);
    // notificationList=result['data'];
    print("resultStatus$result");
    // setState(() {});
    Provider.of<NotificationProvider>(context,listen: false).getNotification();
  }
}


//
// class MyModel with ChangeNotifier {
//   int _counter = 0;
//   int get counter => _counter;
//
//
//   // markAsReadNotification(index, String value) async {
//   //   Map<String, dynamic> params = {};
//   //   params['notificationSno'] = notificationList[index]['notificationSno'];
//   //   notifyListeners();
//   //   var result = await apiService?.put("8056","/api/update_notification",params);
//   //   print("resultStatus$result");
//   //   if(result!=null && result['data']!=null){
//   //     _counter = result['data'];
//   //     notifyListeners();
//   //     getNotification();
//   //   }else{
//   //
//   //   }
//   //   setState(() {});
//   // }
//
// }
