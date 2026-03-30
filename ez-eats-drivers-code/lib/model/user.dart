import 'dart:convert';

import 'package:ezeatsdrivers/resource/odoo_user_response.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'base_model.dart';

class User extends BaseModel{
  int id;
  int partnerId;
  String name;
  String username;
  String sessionId;
  String imageBase64;
  String address;
  String address1;
  String address2;
  double partnerLatitude;
  double partnerLongitude;
  String city;
  String phone;
  int paymentTermId;
  bool isAuthenticated;
  bool authenticateSession;
  User(
      {this.id,
      this.partnerId,
      this.name,
      this.username,
      this.sessionId,
      this.isAuthenticated});

  User.initial()
      : id = 0,
        partnerId=0,
        name = 'Not logged in',
        username = '',
        imageBase64 = "",
        address = "",
        address1 = "",
        address2 = "",
        city = "",
        partnerLatitude = 0,
        partnerLongitude = 0,
        phone = "",
        isAuthenticated = false,
        authenticateSession=true;

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    username = json['username'];
  }
  Future getImage(context) async {
    if (this.imageBase64 == null || this.imageBase64 == "") {
      this.imageBase64 = await Api.instance.getPartnerImage(this.partnerId);
    }
    if (this.imageBase64 == "") {
      return AssetImage('assets/images/blank_profile.jpeg');
    } else {
      return MemoryImage(base64Decode(this.imageBase64));
    }
  }
  User.fromOdooUser(OdooUser user) {
    id = user.uid;
    partnerId = user.partnerId;
    name = user.name;
    username = user.username;
    sessionId = user.sessionId;
    isAuthenticated = user.uid > 0;
  }
  fromUserDetails(Map<String, dynamic> json) {
    address = json2Str(json['contact_address']).replaceAll("\n", " ");
    address1 = json2Str(json['street']).replaceAll("\n", " ");
    address2 = json2Str(json['street2']).replaceAll("\n", " ");
    city = json2Str(json['city']);
    partnerLatitude = json2Double(json['partner_latitude']);
    partnerLongitude = json2Double(json['partner_longitude']);
    phone = json2Str(json['mobile']);
    paymentTermId = json2Many2oneKey(json['property_payment_term_id']);
  }



  getCachedImage() {
    if (this.imageBase64 == "") {
      return Image.asset('assets/images/blank_profile.jpeg');
    } else {
      return Image.memory(base64Decode(this.imageBase64));
    }
  }
  void clearUser() {
    this.id = 0;
    this.partnerId=0;
    this.name = 'Not logged in';
    this.username = '';
    this.imageBase64 = "";
    this.address = "";
    this.address1 = "";
    this.address2 = "";
    this.city = "";
    this.partnerLatitude=0;
    this.partnerLongitude=0;
    this.phone = "";
    this.isAuthenticated = false;
    this.authenticateSession = true;
    this.sessionId ="";
    storeUser();
  }

  void storeUser() async {
    final prefs = await SharedPreferences.getInstance();
    // write
    prefs.setInt('uid', this.id ?? 0);
    prefs.setInt('partnerId', this.partnerId ?? 0);
    prefs.setString('name', this.name ?? '');
    prefs.setString('username', this.username ?? '');
    prefs.setString('sessionId', this.sessionId ?? '');
    prefs.setInt('paymentTermId', this.paymentTermId ?? 0);
    prefs.setBool('isAuthenticated', this.isAuthenticated ?? false);
    prefs.setString('address', this.address ?? "");
    prefs.setString('address1', this.address1 ?? "");
    prefs.setString('address2', this.address2 ?? "");
    prefs.setString('city', this.city ?? "");
    prefs.setDouble('partner_longitude', this.partnerLongitude ?? 0);
    prefs.setDouble('partner_latitude', this.partnerLatitude ?? 0);
    prefs.setString('phone', this.phone ?? "");
    prefs.setBool("isFirstLaunch",false);
  }

  void readUser(Function function) {
    // read
    SharedPreferences.getInstance().then((prefs){
      this.id = prefs.getInt('uid') ?? 0;
      this.partnerId = prefs.getInt('partnerId') ?? 0;
      this.name = prefs.getString('name') ?? '';
      this.username = prefs.getString('username') ?? '';
      this.sessionId = prefs.getString('sessionId') ?? '';
      this.paymentTermId = prefs.getInt('paymentTermId') ?? 0;
      this.isAuthenticated = prefs.getBool('isAuthenticated') ?? false;
      this.authenticateSession = prefs.getBool('authenticateSession') ?? true;
      this.address = prefs.getString('address') ?? "";
      this.address1 = prefs.getString('address1') ?? "";
      this.address2 = prefs.getString('address2') ?? "";
      this.city = prefs.getString('city') ?? "";
      this.partnerLongitude = prefs.getDouble('partner_longitude') ?? 0;
      this.partnerLatitude = prefs.getDouble('partner_latitude') ?? 0;
      this.phone = prefs.getString('phone') ?? "";
      function(this);
    });
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['partnerId'] = this.partnerId;
    data['name'] = this.name;
    data['username'] = this.username;
    data['sessionId'] = this.sessionId;
    return data;
  }
  Map<String, dynamic> profileToJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
//    data['username'] = this.username;
    data['mobile'] = this.phone;
    // data['address'] = this.address;
    data['image'] = this.imageBase64;
    data['street'] = this.address1;
    data['street2'] = this.address2;
    data['city']=this.city;
    return data;
  }
}
