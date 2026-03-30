import 'package:ezeatsdrivers/ui/delivery_in_progress.dart';
import 'package:ezeatsdrivers/ui/delivery_request.dart';
import 'package:ezeatsdrivers/ui/deposit.dart';
import 'package:ezeatsdrivers/ui/driver_currently_available.dart';
import 'package:ezeatsdrivers/ui/driver_currently_unavailable.dart';
import 'package:ezeatsdrivers/ui/earnings.dart';
import 'package:ezeatsdrivers/ui/login.dart';
import 'package:ezeatsdrivers/ui/my_delivery.dart';
import 'package:ezeatsdrivers/ui/settings.dart';
import 'package:ezeatsdrivers/ui/take_picture.dart';
import 'package:ezeatsdrivers/ui/wallet.dart';
import 'package:flutter/material.dart';

import 'app_contstants.dart';

class Router {
  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutePaths.Home:
        return MaterialPageRoute(builder: (_) => DriverUnavailablePage());
      case RoutePaths.Login:
        return MaterialPageRoute(builder: (_) => LoginView());
      case RoutePaths.Available:
        return MaterialPageRoute(builder: (_) => DriverAvailablePage());
      case RoutePaths.DeliveryRequest:
        return MaterialPageRoute(builder: (_) => DeliveryRequestPage(settings.arguments));
      case RoutePaths.DeliveryInProgress:
        return MaterialPageRoute(builder: (_) => DeliveryInProgress());
      case RoutePaths.Settings:
        return MaterialPageRoute(builder: (_) => SettingsView());
      case RoutePaths.Deliveries:
        return MaterialPageRoute(builder: (_) => MyDeliveries());
      case RoutePaths.Wallet:
        return MaterialPageRoute(builder: (_) => MyWallet());
      case RoutePaths.Deposit:
        return MaterialPageRoute(builder: (_) => Deposit(settings.arguments));
      case RoutePaths.TakePicture:
        return MaterialPageRoute(builder: (_) => TakePictureScreen());
      case RoutePaths.Earnings:
        return MaterialPageRoute(builder: (_) => Earnings());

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
