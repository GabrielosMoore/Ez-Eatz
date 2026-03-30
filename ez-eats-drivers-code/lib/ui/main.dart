import 'package:ezeatsdrivers/helper/router.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:ezeatsdrivers/services/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'delivery_in_progress.dart';
import 'driver_currently_available.dart';
import 'driver_currently_unavailable.dart';
import 'login.dart';

final driverTheme = ThemeData(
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
  if (message.containsKey('data')) {
    // Handle data message
    final dynamic data = message['data'];
    if (data is int){
      //Then i have a request for sale order delivery, add to shared prefs
      StreamingSharedPreferences.instance.then((preferences){
        preferences.setString('deliveryRequest',message['data']['route']);
      });
    }
  }
//
//  if (message.containsKey('notification')) {
//    // Handle notification message
//    final dynamic notification = message['notification'];
//
//  }
  StreamingSharedPreferences.instance.then((preferences){
    preferences.setString('deliveryRequest',message['data']['route']);
  });

}

void _handleMessage(Map<String,dynamic> message){
  print(message);
  StreamingSharedPreferences.instance.then((preferences){
    preferences.setString('deliveryRequest',message['data']['route']);
  });
}
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging();
  _firebaseMessaging.configure(
    onMessage: (Map<String, dynamic> message) async {
      print("onMessage: $message");
      _handleMessage(message);
    },

    onBackgroundMessage: myBackgroundMessageHandler,
    onLaunch: (Map<String, dynamic> message) async {
      print("onLaunch: $message");
    },
    onResume: (Map<String, dynamic> message) async {
      print("onResume: $message");
      _handleMessage(message);
    },
  );
  _firebaseMessaging.requestNotificationPermissions(
      const IosNotificationSettings(sound: true, badge: true, alert: true));
  _firebaseMessaging.onIosSettingsRegistered
      .listen((IosNotificationSettings settings) {
    print("Settings registered: $settings");
  });

  //My default home page is the login page.
  Widget _defaultHome = LoginView();

  //Check to see if we have a token stored in shared preferences
  String token = await CustomSharedPreferences().getLoginToken();

  //If we have a token, check to see if it is valid
  if (token.isNotEmpty){
    bool validToken = await Api.instance.authenticateSession(token);
    if(validToken){
      String driverStatus = await Api.instance.getDriverStatus();
      switch(driverStatus){
        case  "available":
          _defaultHome = DriverAvailablePage();
          break;
        case "engaged":
          _defaultHome = DeliveryInProgress();
          break;
        case "unavailable":
          _defaultHome = DriverUnavailablePage();
          break;
        default:
          _defaultHome = DriverUnavailablePage();
      }
    } else {
      //If the session has expired, remove the token from storage.
      CustomSharedPreferences().setLoginToken("");
    }
  }

  runApp(MaterialApp(
      title: 'EZ Eats Driver',
      theme: driverTheme,
      home: _defaultHome,
      onGenerateRoute: Router.generateRoute,

  ));
}