import 'dart:async';

import 'package:ezeatsrestaurant/helper/api.dart';
import 'package:ezeatsrestaurant/helper/validator.dart';
import 'package:ezeatsrestaurant/models/sale_order.dart';
import 'package:ezeatsrestaurant/models/sale_order_line.dart';
import 'package:rxdart/rxdart.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';

import 'base_bloc.dart';

class ArchiveBloc extends BaseBloc with Validators {
  final Api _api = Api.instance;

  StreamController _nameController = BehaviorSubject<String>();
  StreamController _archivedOrderController = BehaviorSubject<List<SaleOrder>>();

  Stream get name => _nameController.stream;
  Stream get archivedOrders => _archivedOrderController.stream;

  ArchiveBloc(){
    _nameController.sink.add(_api.user.name);
    loadArchivedOrders();
    setupReloadListener();
  }


  void setupReloadListener() async{
    //Listen for updates in reload status
    final preferences = await StreamingSharedPreferences.instance;
    Preference<bool> reload = preferences.getBool('updateList', defaultValue: false);
    // "counter" is a Preference<int> - it can do anything a Stream<int> can.
    // We're just going to listen to it and print the value to console.
    reload.listen((needReload) {
      print("IENENIWEJIJNWEIJWEN");
      if (needReload){
        reload.setValue(false);
        loadArchivedOrders();
      }
    });
  }

  @override
  void dispose() {
    _nameController?.close();
    _archivedOrderController?.close();
  }

  Future<void> loadArchivedOrders() async {
    var res = await _api.getRestaurantArchivedOrders();
    List<SaleOrder> saleOrders = List();
    if (res!=null){
      if (res['status']){
        for (var so in res['data']){
          List<SaleOrderLine> listOrderLine = List();
          for (var sol in so['order_lines']){
            Map<String, String> tmpAttrs = {};
            for (var attr in sol['attributes']){
              tmpAttrs.putIfAbsent(attr['name'], () => attr['value']);
            }
            listOrderLine.add(SaleOrderLine(sol['id'],sol['name'], sol['image'].toString()=="false"?"": sol['image'].toString().replaceAll("\n", ""), sol['quantity'],sol['price'],tmpAttrs, sol['confirm_time']));
          }
          Map<String, String> addressMap = {
            "street":so['recipient_address']['street'],
            "street2":so['recipient_address'].containsKey("street2") ? so['recipient_address']['street2'] is bool ? "" :so['recipient_address']['street2'] : "",
            "city":so['recipient_address']['city'],
          };
          saleOrders.add(SaleOrder(so['sale_order'], so['recipient'], addressMap,listOrderLine, so['time']));
        }
      } else {
        _archivedOrderController.sink.addError("You're not allowed to access this application");
      }
    } else {
      _archivedOrderController.sink.addError("An error has occcurred");
    }
    _archivedOrderController.sink.add(saleOrders);
  }

}