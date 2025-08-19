
import 'package:driver/service/apiservice/apiservice.dart';
import '../service/tokenservice/tokenservice.dart';
import 'package:flutter/material.dart';



class NotificationProvider extends ChangeNotifier{

  ApiService apiService=ApiService();
  TokenService? tokenStorage = TokenService();
  List _notificationList=[];
  List  get notificationList => _notificationList;

  //  int  _notificationCount = 0;
  // int get notificationCount => _notificationCount;

  var user={};

  @override
  void initState() {
    // user = tokenService.getUser();
    print("www");
    // print(user);
    // super.initState();
  }


  // deleteNotes(int notesSno){
  //   _activityList.removeWhere((item) => item['notesSno'] == notesSno );
  //   notifyListeners();
  // }

  getNotification()async{
    print('Jawahar');
    user = tokenStorage?.getUser();
    print("user$user");
    Map<String,dynamic> params={"appUserSno":user['appUserSno'],"activeFlag":true};
    var result=await apiService?.get("8056", "/api/get_notification", params);
    if (result != null && result['data'] != null) {
      _notificationList = result['data'];
      print("result$result");
      notifyListeners();
    }else{
      _notificationList=[];
      notifyListeners();
    }

    // setState(() {});
  }


  // getNotificationCount() async {
  //   user = tokenStorage?.getUser();
  //   Map<String, dynamic> params = {};
  //   params['activeFlag'] = true;
  //   params['appUserSno'] = user['appUserSno'];
  //   print('params$params');
  //   var result = (await apiService?.get("8056", "/api/get_notification_count", params));
  //   if(result['data']!=null && result['data'].length > 0){
  //     _notificationCount = result['data'][0]['count'];
  //     print("notificationCount$_notificationCount");
  //   }
  // }

}