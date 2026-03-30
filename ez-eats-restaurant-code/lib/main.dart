import 'package:ezeatsrestaurant/bloc/main_bloc.dart';
import 'package:ezeatsrestaurant/ui/home.dart';
import 'package:ezeatsrestaurant/ui/login.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'helper/router.dart';
import 'package:flutter/services.dart';
void main() => runApp(MyApp());


final restTheme = ThemeData(
  //Colors
    primaryColor: Color(0xffff0000),
    accentColor: Colors.red[900],
    backgroundColor: Color(0xFFF2F2F2),

    //Text styling
    fontFamily: 'Montserrat',
    textTheme: TextTheme(
      headline: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
      title: TextStyle(fontSize: 36.0, fontStyle: FontStyle.italic),
      subhead: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
      subtitle: TextStyle(fontSize: 12.0),
    )
);

Future<dynamic> myBackgroundMessageHandler(Map<String, dynamic> message) {
//  if (message.containsKey('data')) {
//    // Handle data message
//    final dynamic data = message['data'];
//  }
//
//  if (message.containsKey('notification')) {
//    // Handle notification message
//    final dynamic notification = message['notification'];
//  }
  StreamingSharedPreferences.instance.then((preferences){
    preferences.setBool('updateList',true);
  });

  // Or do other work.
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  MainBloc bloc = MainBloc();
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging();
  StreamingSharedPreferences preferences;

  @override
  void initState() {
    super.initState();
    //Don't need anything too complicated here... If the app is closed, the notification will pop up
    //If the application is open, no notification will popup, so, update a shared preferences stream
    //That is listened to by the HomePage and ArchivedPage
    StreamingSharedPreferences.instance.then((instance){
      preferences = instance;
    });

    _firebaseMessaging.configure(
      onMessage: (Map<String, dynamic> message) async {
        _updateSharedPrefStream(message);
      },
      onBackgroundMessage: myBackgroundMessageHandler,

      onLaunch: (Map<String, dynamic> message) async {
        _updateSharedPrefStream(message);
      },
      onResume: (Map<String, dynamic> message) async {
        _updateSharedPrefStream(message);
      },
    );
    _firebaseMessaging.requestNotificationPermissions(
        const IosNotificationSettings(sound: true, badge: true, alert: true));
    _firebaseMessaging.onIosSettingsRegistered.listen((IosNotificationSettings settings) {
    });
  }
  @override
  void dispose() {
    bloc?.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    return StreamBuilder(
      stream: bloc.authStatus,
      builder: (context, snapshot) {
        if (snapshot.hasData){
          return MaterialApp(
            title: 'EZ Eats Restaurant',
            theme: restTheme,
            home: HomePage(),
            onGenerateRoute: Router.generateRoute,
          );
        } else if (snapshot.hasError){
          return MaterialApp(
            title: 'EZ Eats Restaurant',
            theme: restTheme,
            home: LoginPage(),
            onGenerateRoute: Router.generateRoute,
          );
        }
        return Container(
          decoration: new BoxDecoration(color: Colors.white),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      }
    );
  }

  Future<void> _updateSharedPrefStream(Map<String, dynamic> message) async {
    //Ignore message.. it isn't important.... may come in use for future though
    if (preferences==null){
      preferences = await StreamingSharedPreferences.instance;
    }
    preferences.setBool('updateList',true);
  }
}
