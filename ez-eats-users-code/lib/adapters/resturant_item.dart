import 'package:EZ_Delivery/models/resturant_item.dart';
import 'package:flutter/material.dart';


class ResturantListItem extends StatelessWidget {
  final ResturantItem _resturantItem;

  ResturantListItem(this._resturantItem);

  @override
  Widget build(BuildContext context) {
    return ListTile(
        leading: Image.asset(_resturantItem.image,fit: BoxFit.contain,height: 32,),
        title: Text(_resturantItem.title),
        subtitle: Text(_resturantItem.subtitle));
  }
}
