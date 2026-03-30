import 'package:flutter/material.dart';

import 'adapters/resturant_item.dart';
import 'models/resturant_item.dart';

class CategoryList extends StatelessWidget {
  final List<ResturantItem> _resturantItems;

  CategoryList(this._resturantItems);

  @override
  Widget build(BuildContext context) {
    return new ListView(
      // scrollDirection: Axis.horizontal,
      padding: new EdgeInsets.symmetric(vertical: 8.0),
      children: _buildContactsList(),
    );
  }

  List<ResturantListItem> _buildContactsList() {
    return _resturantItems
        .map((product) => new ResturantListItem(product))
        .toList();
  }
}
