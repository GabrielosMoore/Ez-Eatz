import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:flutter/material.dart';
import 'custom_widgets/application_bar.dart';
import 'custom_widgets/drawer.dart';

class DriverUnavailablePage extends StatelessWidget {
 @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      drawer: DriverDetailDrawer(),
      appBar: buildAppBar(context, "Home",
          isSearchView: false, showHome: true, elevation: 0.0),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              "Welcome Driver",
              style: heading0(),
            ),
            Image.asset(
              'assets/images/driver_home_car2.png',
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28.0),
              child: Text(
                "Click \"available\" to start receiving delivery requests",
                style: greyHeading2(),
                textAlign: TextAlign.center,
              ),
            ),
            ButtonTheme(
              minWidth: double.infinity,
              height: 35.0,
              child: RaisedButton(
                  onPressed: () =>
                      Navigator.pushNamedAndRemoveUntil(context, RoutePaths.Available,  (Route<dynamic> route) => false),
                  child: Text("Available"),
                  shape: RoundedRectangleBorder(
                      borderRadius: new BorderRadius.circular(30.0)),
                  textColor: Colors.white,
                  color: Theme.of(context).primaryColor),
            ),
          ],
        ),
      ),
    );
  }
}
