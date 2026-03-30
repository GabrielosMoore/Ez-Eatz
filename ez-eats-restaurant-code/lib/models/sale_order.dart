import 'package:ezeatsrestaurant/models/base_model.dart';
import 'package:ezeatsrestaurant/models/sale_order_line.dart';

class SaleOrder extends BaseModel{
  String name;
  String recipient;
  Map<String, String> address;
  List<SaleOrderLine> orderLines;
  String confirmTime;

  SaleOrder(this.name, this.recipient, this.address, this.orderLines, this.confirmTime);

  String get fullAddress => address.values.join(",");
}

