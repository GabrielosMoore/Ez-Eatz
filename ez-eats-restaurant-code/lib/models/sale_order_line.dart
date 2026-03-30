import 'package:ezeatsrestaurant/models/base_model.dart';
class SaleOrderLine {
  int id;
  String name;
  double quantity;
  double price;
  String image;
  String confirmTime;
  Map<String, String> attributes;

  SaleOrderLine(this.id, this.name, this.image, this.quantity, this.price, this.attributes, this.confirmTime);
}