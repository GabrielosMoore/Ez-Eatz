import 'package:EZ_Delivery/category_list.dart';
import 'package:flutter/material.dart';

import 'models/resturant_item.dart';

class CategoryPage extends StatelessWidget {
  _buildCategoryList() {
    return <ResturantItem>[
      const ResturantItem(
          title: 'Romain Hoogmoed', subtitle: 'romain.hoogmoed@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
      const ResturantItem(
          title: 'Emilie Olsen', subtitle: 'emilie.olsen@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
      const ResturantItem(
          title: 'Nishant Srivastava', subtitle: 'nishant.srivastava@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
      const ResturantItem(
          title: 'Romain Hoogmoed', subtitle: 'romain.hoogmoed@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
      const ResturantItem(
          title: 'Emilie Olsen', subtitle: 'emilie.olsen@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
      const ResturantItem(
          title: 'Nishant Srivastava', subtitle: 'nishant.srivastava@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
      const ResturantItem(
          title: 'Romain Hoogmoed', subtitle: 'romain.hoogmoed@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
      const ResturantItem(
          title: 'Emilie Olsen', subtitle: 'emilie.olsen@example.com',image:'assets/home_drinks.webp',resturant: 'nameofresturant'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: CategoryList(_buildCategoryList()));
  }
}
