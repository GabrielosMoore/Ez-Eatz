import 'dart:core';
import 'package:ezeatsrestaurant/models/user.dart';
import 'package:ezeatsrestaurant/resource/odoo_api.dart';
import 'package:ezeatsrestaurant/resource/odoo_user_response.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// The service responsible for networking requests
class Api {
  static const db = 'www.ezeatstt.com';
  static const endpoint = "https://$db";
  static Api apiInstance;
  OdooClient client = OdooClient(endpoint);
  OdooUser user;
  User customUser;

  static get instance {
    if (apiInstance == null) {
      apiInstance = Api();
    }
    return apiInstance;
  }

  void clearSession() {
    user = OdooUser();
    customUser = null;
    client.setSessionId("");
    updateFirebaseToken(delete: true);

  }

  updateFirebaseToken({delete=false}) async {
    final FirebaseMessaging _fcm = FirebaseMessaging();
    String fcmToken = await _fcm.getToken();
    Map map = {};
    if(!delete){
      map["token"] = fcmToken;
    }
    await client.callController("/pushnotification/user", map);
  }

  Future<bool> authenticate(String login, String password) async {
    await client.connect();
    final AuthenticateCallback auth =
        await client.authenticate(login, password, db);
    if (auth.isSuccess) {
      user = auth.getUser();
      customUser = User.fromOdooUser(user);
      updateFirebaseToken();
    }
    return auth.isSuccess;
  }

  String getSessionId() {
    var sessionId = "";
    sessionId = user.sessionId;
    return sessionId;
  }

  Future<bool> authenticateSession(String sessionId) async {
    client.debugRPC(true);
    bool retval = false;
    client.setSessionId(sessionId);
    var result = await client.getSessionInfo();
    if (!result.hasError()) {
      user = OdooUser().parse(result, sessionId);
      customUser = User.fromOdooUser(user);
      retval = true;
    }
    return retval;
  }

  Future<User> getUserProfile() async {
    if (customUser == null) {
      customUser = User.initial();
    }
    return customUser;
  }

  Future<String> getPartnerImage(int partnerId) async {
    String output = "";
    if (user.uid != false) {
      final domain = [
        ["id", "=", partnerId]
      ];
      final fields = ["id", "image_small"];
      final result = await client.searchRead("res.partner", domain, fields,
          limit: 1, offset: 0, order: "");
      if (!result.hasError()) {
        final data = result.getResult();
        final records = data['records'];
        records.forEach((element) => output = element['image_small'] ?? "");
      } else {
        print(result.getError());
      }
    }
    return output;
  }

  validateRestaurant() async {
    if (user.uid != false){
      var res = await client.callController("/restaurant/login", {});
      return res.getResult();
    }
  }
  updateDriverLocation(double latitude, double longitude) {
    if (user.uid != false){
      Map map = {
        "latitude": latitude,
        "longitude": longitude
      };
      client.callController("/driver/location", map).then((val)=>{
        //going with then instead of await to not block the app
      });
    }
  }


  getRestaurantCurrentOrders() async {
    var res = await client.callController("/restaurant/currentOrders", {});
    return res.getResult();
  }

  processLines(lineIds) async {
    Map map = {
      "ids": lineIds
    };
    var res = await client.callController("/restaurant/confirmLines", map);
    return res.getResult();
  }

  getRestaurantArchivedOrders() async {
    var res = await client.callController("/restaurant/archivedOrders", {});
    return res.getResult();
  }

  sendRestaurantCustomOrder(String fullName, String price, String phone, String addressOne, String city, String order) async {
    Map map = {
      "fullName":fullName,
      "price":price,
      "phone":phone,
      "addressOne":addressOne,
      "city":city,
      "order":order
    };

    var res = await client.callController("/restaurant/customOrder", map);
    return res.getResult();
  }
}

