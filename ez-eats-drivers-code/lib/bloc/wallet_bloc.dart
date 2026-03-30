import 'dart:async';
import 'package:ezeatsdrivers/bloc/base_bloc.dart';
import 'package:ezeatsdrivers/helper/validator.dart';
import 'package:ezeatsdrivers/model/delivery_item.dart';
import 'package:ezeatsdrivers/model/sale_order.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';
import "package:collection/collection.dart";

class WalletBloc extends BaseBloc with Validators {
  final Api _api = Api.instance;

  StreamController _walletController = BehaviorSubject<dynamic>();

  Stream<dynamic> get walletItems => _walletController.stream;

  WalletBloc(){
    loadWallet();
  }
  @override
  void dispose() {
    _walletController?.close();
  }

  void loadWallet() async {
    var saleOrderLineIds;
    var nameAndDescription;
    var nameOnly;
    var descriptionOnly;
    var deliveredSaleOrderList = List<SaleOrder>();
    SaleOrder currSaleOrder;

    _api.getDriverDeliveredOrders().then((deliveredOrders) async =>
    {
      if(deliveredOrders != null){
        for (var sale_order in deliveredOrders){
          currSaleOrder = SaleOrder(sale_order['id'],sale_order['name'],datetime: sale_order['confirmation_date'], itemTotal: sale_order['amount_total'], delivery: sale_order['delivery_price'], depositAccepted: sale_order['deposit_accepted']),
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
                  "Price": NumberFormat.simpleCurrency()
                      .format(x['price_total']).toString()
                }
            )),
          },
          deliveredSaleOrderList.add(currSaleOrder),
        },
        groupData(deliveredSaleOrderList)
      },
    });

  }

  groupData(List<SaleOrder> deliveredSaleOrderList) {
    var newList = groupBy(deliveredSaleOrderList, (SaleOrder saleOrder)=>saleOrder.date);
    _walletController.sink.add(newList);
  }

}