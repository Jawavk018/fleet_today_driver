import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_share/flutter_share.dart';

class Share extends StatefulWidget {
  const Share({Key? key}) : super(key: key);

  @override
  State<Share> createState() => _ShareState();
}

class _ShareState extends State<Share> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(
              color: Colors.white, //change your color here
            ),
            title: const Text(
              'Share',
              style: TextStyle(color: Colors.white),
            ),
            bottom: const TabBar(
              tabs: [
                Tab(
                  icon: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(Icons.directions_bus_filled_rounded, color: Colors.white),
                      ),
                      SizedBox(
                        width: 0,
                      ),
                      Text(
                        'Driver', // Text for the "IN" tab
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ), // Adjust the font size of the tab text
                      ),
                    ],
                  ), // Icon for the "IN" tab
                ),
                Tab(
                  icon: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 0,
                      ),
                      Text(
                        'User', // Text for the "OUT" tab
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ), // Adjust the font size of the tab text
                      ),
                    ],
                  ), // Icon for the "OUT" tab
                ),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 10,),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Share the Driver link to Install',style: TextStyle(fontSize: 14, color: Colors.black),),
                  ),
                  SizedBox(height: 10,),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          backgroundColor:  Colors.yellow
                      ),
                      onPressed: () {
                        shareDriverApp();
                      },
                      child: Text('Share',style: TextStyle(fontSize: 14, color: Colors.black),),
                    ),
                  ),
                  SizedBox(height: 15,),
                  Text('(OR)',style: TextStyle(fontSize: 20,color: Colors.black),),
                  SizedBox(height: 10,),
                  Text('Scan to install the Android App',style: TextStyle(fontSize: 14,color: Colors.black),),
                  Image(image: AssetImage('assets/driver_qr.png'))
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 10,),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('Share the User link to Install',style: TextStyle(fontSize: 14, color: Colors.black),),
                  ),
                  SizedBox(height: 10,),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5.0),
                          ),
                          backgroundColor:  Colors.yellow
                      ),
                      onPressed: () {
                        shareUserApp();
                      },
                      child: Text('Share',style: TextStyle(fontSize: 14, color: Colors.black),),
                    ),
                  ),
                  SizedBox(height: 15,),
                  Text('(OR)',style: TextStyle(fontSize: 20,color: Colors.black),),
                  SizedBox(height: 10,),
                  Text('Scan to install the Android App',style: TextStyle(fontSize: 14,color: Colors.black),),
                  Image(image: AssetImage('assets/user_qr.png'))
                ],
              ),
            ],
          ),
        ),
      );
  }

  Future<void> shareDriverApp() async {
    await FlutterShare.share(
        title: 'Check out this awesome app!',
        text: 'check out this amazing app: Driver Today',
        linkUrl: 'https://play.google.com/store/apps/details?id=com.fleettoday.driver&pcampaignid=web_share',  // Replace with your actual app link
        chooserTitle: 'Share App Link'
    );
  }

  Future<void> shareUserApp() async {
    await FlutterShare.share(
        title: 'Check out this awesome app!',
        text: 'check out this amazing app: Fleet Today',
        linkUrl: 'https://play.google.com/store/apps/details?id=com.user.fleetuser&pcampaignid=web_share',  // Replace with your actual app link
        chooserTitle: 'Share App Link'
    );
  }
}
