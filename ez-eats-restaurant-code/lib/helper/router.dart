
import 'package:ezeatsrestaurant/ui/archived.dart';
import 'package:ezeatsrestaurant/ui/home.dart';
import 'package:ezeatsrestaurant/ui/login.dart';
import 'package:ezeatsrestaurant/ui/restaurant_order.dart';
import 'package:flutter/material.dart';

import 'app_contstants.dart';

class Router {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutePaths.Login:
        return MaterialPageRoute(builder: (_) => LoginPage());
      case RoutePaths.Home:
        return MaterialPageRoute(builder: (_) => HomePage());
      case RoutePaths.ArchivedOrder:
        return MaterialPageRoute(builder: (_) => ArchivedPage());
      case RoutePaths.RestaurantOrder:
        return MaterialPageRoute(builder: (_) => RestaurantOrderPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
          backgroundColor: const Color(0xFFF2F2F2),
            body: Center(
              child: Text('No Route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
