import 'package:driver/Notification/notification_provider.dart';
import 'package:driver/portal/splash_screen.dart';
import 'package:driver/service/tokenservice/tokenservice.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart' as permissionHandler;
import 'package:flutter/material.dart';
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:location/location.dart';
import 'package:provider/provider.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';


AndroidNotificationChannel channel = const AndroidNotificationChannel(
  "high_importance_channel",
  "high importanceNotifications",
  importance: Importance.high,
  enableVibration: false,
);

int _badgeCount = 2;


final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  _updateBadgeCount();
  print("A bg message just showed up : ${message.messageId}");
  return;
}

void _updateBadgeCount() {
  _badgeCount++;
  FlutterAppBadger.updateBadgeCount(_badgeCount);
}


Future<void> main() async {
  TokenService? tokenStorage = TokenService();
var user;
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeNotifications();
  await Firebase.initializeApp();
  var messaging = FirebaseMessaging.instance;
  messaging.getToken().then((value) {
    print("fcmtoken123$value");
  });
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
      AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (context)=> NotificationProvider()),
  ], child: MyApp()));
}

Future<void> _initializeNotifications() async {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Request notification permissions
  await _requestNotificationPermissions();
}

Future<void> _requestNotificationPermissions() async {
  permissionHandler.PermissionStatus status = await permissionHandler.Permission.notification.request();
  if (status.isGranted) {
    print("Notification permission granted");
  } else if (status.isDenied) {
    print("Notification permission denied");
  } else if (status.isPermanentlyDenied) {
    permissionHandler.openAppSettings();
  }
}


class MyApp extends StatelessWidget {
   MyApp({super.key});
  Color _primaryColor = HexColor('#DC54FE');
  Color _accentColor = HexColor('#8A02AE');

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = ThemeData();
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primaryColor: _primaryColor,
        colorScheme: theme.colorScheme.copyWith(secondary:_accentColor),
        scaffoldBackgroundColor: Color(0xFFFFFFFF),
      ),
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

