import 'dart:async';

import 'package:ezeatsdrivers/bloc/base_bloc.dart';
import 'package:ezeatsdrivers/model/delivery_item.dart';
import 'package:ezeatsdrivers/model/sale_order.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class MyDeliveryBloc extends BaseBloc {
  final Api _api = Api.instance;
  StreamController _pendingController = BehaviorSubject<List<SaleOrder>>();
  StreamController _deliveredController  = BehaviorSubject();

  Stream get pendingOrders => _pendingController.stream;
  Stream get deliveredOrders => _deliveredController.stream;

  MyDeliveryBloc(){
    var saleOrderLineIds;
    var nameAndDescription;
    var nameOnly;
    var descriptionOnly;
    var pendingSaleOrderList = List<SaleOrder>();
    var deliveredSaleOrderList = List<SaleOrder>();
    SaleOrder currSaleOrder;
    _api.getDriverPendingOrders().then((pendingOrders) async =>
    {
      if(pendingOrders != null){
        for (var sale_order in pendingOrders){
          currSaleOrder = SaleOrder(sale_order['id'],sale_order['name']),
          saleOrderLineIds =
          await _api.getSaleOrderLineIdDetails(sale_order['order_line']),
          for (var x in saleOrderLineIds) {
            nameAndDescription = x['name'],
            nameOnly = nameAndDescription.split('(')[0],
            descriptionOnly = "",
            if (nameAndDescription.contains(")")){
              descriptionOnly =
                  nameAndDescription.split('(')[1].replaceAll(")", ""),
            },
            currSaleOrder.saleOrderLine.add(DeliveryModel(
                x['id'], x['product_id'][0], nameOnly, descriptionOnly, "",
                {"Qty": x['product_uom_qty'].toInt().toString(),
                  "Price:": NumberFormat.simpleCurrency()
                      .format(x['price_total']).toString()
                }
            )),

          },
          pendingSaleOrderList.add(currSaleOrder),
        },
         _pendingController.sink.add(pendingSaleOrderList)
      },
    });

    _api.getDriverDeliveredOrders().then((deliveredOrders) async =>
    {
      if(deliveredOrders != null){
        for (var sale_order in deliveredOrders){
          currSaleOrder = SaleOrder(sale_order['id'],sale_order['name']),
          saleOrderLineIds =
          await _api.getSaleOrderLineIdDetails(sale_order['order_line']),
          for (var x in saleOrderLineIds) {
            nameAndDescription = x['name'],
            nameOnly = nameAndDescription.split('(')[0],
            descriptionOnly = "",
            if (nameAndDescription.contains(")")){
              descriptionOnly =
                  nameAndDescription.split('(')[1].replaceAll(")", ""),
            },
            currSaleOrder.saleOrderLine.add(DeliveryModel(
                x['id'], x['product_id'][0], nameOnly, descriptionOnly, "",
                {"Qty": x['product_uom_qty'].toInt().toString(),
                  "Price:": NumberFormat.simpleCurrency()
                      .format(x['price_total']).toString()
                }
            )),
          },
          deliveredSaleOrderList.add(currSaleOrder),
        },
        _deliveredController.sink.add(deliveredSaleOrderList)
      },
    });
  }


  @override
  void dispose() {
    _pendingController?.close();
    _deliveredController?.close();
  }
}
