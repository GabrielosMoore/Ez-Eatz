import 'dart:async';

import 'package:ezeatsdrivers/bloc/base_bloc.dart';
import 'package:ezeatsdrivers/model/delivery_item.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class DeliveryBloc extends BaseBloc {
  final Api _api = Api.instance;
  StreamController _itemController = BehaviorSubject<List<dynamic>>();
  StreamController _orderController  = BehaviorSubject();
  StreamController _deliverController = BehaviorSubject<bool>();

  Sink get orderNumber => _orderController.sink;
  Stream get deliveries => _itemController.stream;
  Stream get orderAcceptance => _deliverController.stream;

  var address = "";

  DeliveryBloc(){
    var saleOrder;
    var saleOrderLineIds;
    var nameAndDescription;
    var nameOnly;
    var descriptionOnly;
    List list = List();
    _orderController.stream.listen((orderId) async => {
        saleOrder = await _api.getSaleOrder(orderId),
        if (saleOrder!= null && saleOrder.length>0){
          saleOrderLineIds = await _api.getSaleOrderLineIdDetails(
          saleOrder[0]['order_line']),
          address = "${saleOrder[0]["address"]["street"]},${saleOrder[0]["address"]["street2"]},${saleOrder[0]["address"]["city"]}".replaceAll(",,", ","),
          list.clear(),
          for (var x in saleOrderLineIds) {
            nameAndDescription = x['name'],
            nameOnly = nameAndDescription.split('(')[0],
            descriptionOnly = "",
            if (nameAndDescription.contains(")")){
              descriptionOnly = nameAndDescription.split('(')[1].replaceAll(")",""),
            },
            list.add(DeliveryModel(x['id'],x['product_id'][0],nameOnly, descriptionOnly,"",
                {"Qty": x['product_uom_qty'].toInt().toString(),
                  "Price:": NumberFormat.simpleCurrency()
                      .format(x['price_total']).toString()
                }
            )),
          },
          _itemController.sink.add(list)
        },
    });
  }

  @override
  void dispose() {
    _itemController?.close();
    _orderController?.close();
    _deliverController?.close();
  }

  Future<bool> acceptOrder(int deliveryOrderId) async{
    var status = await _api.acceptDeliveryReq(deliveryOrderId);
    return status["status"] as bool;
  }

  rejectOrder(int deliveryOrderId) async{
    await _api.rejectOrder(deliveryOrderId);

  }


  }
