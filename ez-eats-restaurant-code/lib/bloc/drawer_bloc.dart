import 'dart:async';
import 'dart:convert';
import 'package:ezeatsrestaurant/helper/api.dart';
import 'package:ezeatsrestaurant/helper/shared_preferences.dart';
import 'package:flutter/cupertino.dart';
import 'package:rxdart/rxdart.dart';

import 'base_bloc.dart';

class DrawerBloc extends BaseBloc {
  final Api _api = Api.instance;

  StreamController _emailController = BehaviorSubject<String>();
  StreamController _nameController = BehaviorSubject<String>();
  StreamController _pictureController = BehaviorSubject<String>();

  Stream<String> get email => _emailController.stream;
  Stream<String> get name => _nameController.stream;
  Stream<String> get picture => _pictureController.stream;

  DrawerBloc(){
    this.loadData();
  }
  void loadData() async{
    var res = await _api.getUserProfile();
    _emailController.sink.add(res.username);
    _nameController.sink.add(res.name);
  }

  Future<void> logout() async {
    _api.clearSession();
    CustomSharedPreferences().setLoginToken("");
  }

  Future getImage() async {
    var user = await _api.getUserProfile();

    if (user.imageBase64 == null) {
      user.imageBase64 = await _api.getPartnerImage(user.partnerId);
    }
    if (user.imageBase64 == "") {
      return AssetImage('assets/images/blank_profile.jpeg');
    } else {
      return MemoryImage(base64Decode(user.imageBase64));
    }
  }


  @override
  void dispose() {
    _emailController?.close();
    _nameController?.close();
    _pictureController?.close();
  }

}