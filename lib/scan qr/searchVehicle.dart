import 'package:flutter/material.dart';

import '../service/apiservice/apiservice.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';

class SearchVehicle extends StatefulWidget {
  const SearchVehicle({Key? key}) : super(key: key);

  @override
  State<SearchVehicle> createState() => _SearchVehicleState();
}



class _SearchVehicleState extends State<SearchVehicle> {

  TextEditingController _textController = TextEditingController();
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();
  ApiService apiService = ApiService();

  List<dynamic>? newDataList;

  late List vehicleList=[];

  late var user;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    user=tokenStorage?.getUser();
    getVehicle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(
          color: Colors.white, //change your color here
        ),
        backgroundColor: Colors.black,
        title: Text("Select Source",style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _textController,
              autofocus: false,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search Here...',
              ),
              onChanged: onItemChanged,
            ),
          ),
          Expanded(
            child: newDataList != null && newDataList!.length > 0
                ? ListView(
              padding: EdgeInsets.all(12.0),
              children: newDataList!.map((data) {
                return ListTile(
                    title: Text(data["vehicleRegNumber"]),
                    onTap: () {
                      print(data);
                      Navigator.pop(context, data);
                    });
              }).toList(),
            )
                : Container(),
          )
        ],
      ),
    );
  }
onItemChanged(String value) {
  print('hiiii');
  newDataList = vehicleList.where((string) {
    return string['vehicleRegNumber'].toLowerCase().contains(value.toLowerCase());
  }).toList();
  print("newDataList$newDataList");
  setState(() {});
}
  getVehicle() async{
    Map<String, dynamic> params = {};
    params['orgSno']=user['orgSno'];
    params['driverSno']=user['driverSno'];
    params['roleCd']=6;
    params['vehicleType']='all';
// print("params$params");
    var result = (await apiService?.get("8053", "/api/get_org_vehicle", params));
    // print("result$result");
    if(result!=null && result['data']!=null){
      vehicleList=result['data'];
      print("vehicleList$vehicleList");

    }
    newDataList = List.from(vehicleList);
    print(newDataList);
    setState(() {});
  }
}
