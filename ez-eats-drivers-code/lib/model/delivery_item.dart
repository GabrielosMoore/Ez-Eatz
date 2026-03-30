import 'package:ezeatsdrivers/model/base_model.dart';

class DeliveryModel extends BaseModel {
  int id;
  int productId;
  String name;
  String description;
  String location;
  Map<String, String> properties;
  int quantity;
  String get price=> properties["Price"];

  DeliveryModel(this.id, this.productId, this.name, this.description, this.location,
      this.properties);
}
