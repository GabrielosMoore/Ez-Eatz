import 'dart:async';
import 'package:ezeatsrestaurant/helper/api.dart';
import 'package:ezeatsrestaurant/helper/validator.dart';
import 'package:ezeatsrestaurant/models/sale_order.dart';
import 'package:ezeatsrestaurant/models/sale_order_line.dart';
import 'package:rxdart/rxdart.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';

import 'base_bloc.dart';

class HomeBloc extends BaseBloc with Validators {
  final Api _api = Api.instance;

  StreamController _nameController = BehaviorSubject<String>();
  StreamController _currentOrderController = BehaviorSubject<List<SaleOrder>>();

  Stream get name => _nameController.stream;
  Stream get currentOrders => _currentOrderController.stream;

  HomeBloc(){
    _nameController.sink.add(_api.user.name);
    loadCurrentOrders();
    setupReloadListener();
  }

  @override
  void dispose() {
    _nameController?.close();
    _currentOrderController?.close();
  }


  void setupReloadListener() async{
    //Listen for updates in reload status
    final preferences = await StreamingSharedPreferences.instance;
    Preference<bool> reload = preferences.getBool('updateList', defaultValue: false);
    // "counter" is a Preference<int> - it can do anything a Stream<int> can.
    // We're just going to listen to it and print the value to console.
    reload.listen((needReload) {
      if (needReload){
        reload.setValue(false);
        //Reload after 3 seconds to give the odoo server time to finish processing the order and setting state etc
        Future.delayed(const Duration(seconds: 3), () {
          _currentOrderController.sink.addError("reloading");
          loadCurrentOrders();
        });

      }
    });
  }

  Future<void> loadCurrentOrders() async {
    var res = await _api.getRestaurantCurrentOrders();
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
            "street":so['recipient_address'].containsKey("street") ? so['recipient_address']['street'] is bool ? "" :so['recipient_address']['street'] : "",
            "street2":so['recipient_address'].containsKey("street2") ? so['recipient_address']['street2'] is bool ? "" :so['recipient_address']['street2'] : "",
            "city":so['recipient_address'].containsKey("city") ? so['recipient_address']['city'] is bool ? "" :so['recipient_address']['city'] : ""
          };
          saleOrders.add(SaleOrder(so['sale_order'], so['recipient'], addressMap,listOrderLine, so['time']));
        }
      } else {
        _currentOrderController.sink.addError("You're not allowed to access this application");
      }
    } else {
      _currentOrderController.sink.addError("An error has occcurred");
    }

    _currentOrderController.sink.add(saleOrders.reversed.toList());
  }

  Future<bool> processOrder(SaleOrder saleOrder) async {
    _currentOrderController.sink.addError("reloading");
    var lineIds = saleOrder.orderLines.map((sol) => sol.id).toList();
    var res = await _api.processLines(lineIds);
    loadCurrentOrders();
    return (res!= null && res['status']);
  }

}