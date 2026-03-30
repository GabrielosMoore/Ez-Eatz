import 'package:ezeatsdrivers/model/base_model.dart';
import 'package:ezeatsdrivers/model/delivery_item.dart';
import 'package:intl/intl.dart';

class SaleOrder extends BaseModel {
  int id;
  String name;
  String datetime;
  String get date => DateFormat('dd MMMM yyyy').format(DateTime.parse(datetime));
  List<DeliveryModel> saleOrderLine;
  double itemTotal;
  double delivery;
  double get total => itemTotal + delivery;
  bool depositAccepted;

  SaleOrder(this.id, this.name, {this.saleOrderLine, this.datetime="", this.itemTotal=0.0, this.delivery=0.0, this.depositAccepted=false}){
    if (this.saleOrderLine==null){
      this.saleOrderLine = List();
    }
  }

  static get empty => SaleOrder(1,"");
}
