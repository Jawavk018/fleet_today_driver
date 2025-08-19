import 'package:driver/Attendance/attendance.dart';
import 'package:driver/color/colors.dart';
import 'package:flutter/material.dart';
import '../fuel/fuel.dart';
import '../service/commonservice/commonservice.dart';
import '../service/tokenservice/tokenservice.dart';

class DriverAction extends StatefulWidget {
  const DriverAction({Key? key}) : super(key: key);

  @override
  State<DriverAction> createState() => _DriverActionState();
}

class _DriverActionState extends State<DriverAction> {
  TokenService? tokenStorage = TokenService();
  CommonService? commonService = CommonService();
  late var user;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    user=tokenStorage?.getUser();

    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primary,
        iconTheme: const IconThemeData(
          color: white, //change your color here
        ),
        title: Text("Driver Actions", style: TextStyle(color: white),),
      ),
      body: ListView(
        children: [
          Card(
            color: Colors.white,
            surfaceTintColor: Colors.transparent,
            elevation: 2,
            child: Column(
              children: [
                SizedBox(height: 20,),
                Text('${user['orgName']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: Colors.orange), ),
                SizedBox(height: 30,),
                Image.asset(
                  "assets/driver.png",
                  height: 100,
                  width: 100,
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                       Text('${user['driverName']} ',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.black)),
                      const SizedBox(
                        height: 10,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: 250,
                          height: 50,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              color: btnclr),
                          child: TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(
                              color: white,
                              Icons.drive_eta_rounded,
                              size: 24.0,
                            ),
                            label:  user['drivedKm'] ==null ? Text(
                              "0 KM",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, color: white),
                            ):Text(
                              "${user['drivedKm']} KM",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, color: white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(padding: EdgeInsets.all(10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: GestureDetector(
                      onTap: (){
                        var result= verifyKycStatus();
                        print("FFFFF${user['driverDtl']["kycStatus"]=="20"}");
                        print("resulktttt$result");
                        if(result){
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => Attendance()),
                          );
                        }else{
                          commonService?.presentToast("Your Driver KYC is not verified, Please Contact Your Operator ");
                        }

                      },
                      child: Padding(
                        padding: EdgeInsets.all(10),
                          child: Card(
                            color: Colors.white,
                            surfaceTintColor: Colors.transparent,
                            elevation: 2,
                            child: Center(
                              child: Column(
                                children: <Widget>[
                                  Padding(padding: EdgeInsets.all(10),
                                  child: Image.asset(
                                      'assets/calendar.png',height: 60)),
                                  (user['isDriving'] == null || !user['isDriving']) ?
                                  const Padding(padding: EdgeInsets.all(10),
                                      child:
                                      Text(
                                        'Start drive',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold),
                                      )):
                                  const Padding(padding: EdgeInsets.all(10),

                                      child:
                                      Text(
                                        'End drive',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold),
                                      )),
                                ],
                              ),
                            ),
                          ),
                      ),
                    )),
                    Expanded(child: GestureDetector(
                      onTap: (){
                        var result= verifyAttendance();
                        print(result);
                        if(result){
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const Fuel()),
                          );
                        }else{
                          commonService?.presentToast("Please Make sure your attendance");
                        }
                      },
                      child: Padding(
                        padding: EdgeInsets.all(10),
                          child: Card(
                            color: Colors.white,
                            surfaceTintColor: Colors.transparent,
                            elevation: 2,
                            child: Center(
                                child:Column(
                                  children: <Widget>[
                                    Padding(padding: EdgeInsets.all(10),
                                    child: Image.asset(
                                        'assets/fuel.png',height: 60)),
                                    Padding(padding: EdgeInsets.all(10),
                                        child:Text(
                                          'Fuel',
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold),
                                        )),
                                  ],
                                )
                            ),
                          ),
                      ),
                    )),
                  ],
                ),)
              ],
            ),
          )
        ],
      ),
    );
  }
  verifyAttendance(){
        if(user['driverInfo']['driverAttendanceSno']==null){
          return false;
        }else{
          return true;
        }
  }

  verifyKycStatus(){
    if(user['driverDtl']["kycStatus"]=="58" || user['driverDtl']["kycStatus"]=="20"){
      return false;
    }else{
      return true;
    }
  }

}
