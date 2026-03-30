import 'dart:async';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:ezeatsdrivers/bloc/driver_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'custom_widgets/application_bar.dart';
import 'custom_widgets/drawer.dart';

class DriverAvailablePage extends StatefulWidget {
  static final CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(10.311067, -61.321206),
    zoom: 9,
  );

  @override
  _DriverAvailablePageState createState() => _DriverAvailablePageState();
}

class _DriverAvailablePageState extends State<DriverAvailablePage> {
  var bloc = new DriverBloc();
  GoogleMapController mapController;
  StreamSubscription<Position> positionStream;
  var location = new Geolocator();

  Set<Marker> markers = Set();

  void setupListener() async{
    //Listen for updates in reload status
    final preferences = await StreamingSharedPreferences.instance;
    Preference<String> reload = preferences.getString('deliveryRequest', defaultValue: "");
    // "counter" is a Preference<int> - it can do anything a Stream<int> can.
    // We're just going to listen to it and print the value to console.
    reload.listen((deliveryRequest) {
      if (deliveryRequest.length>0){
        int req = int.parse(deliveryRequest);
        reload.setValue("");
        Navigator.pushNamedAndRemoveUntil(context, RoutePaths.DeliveryRequest,  (Route<dynamic> route) => false, arguments: req);
      }
    });
  }
  
  _DriverAvailablePageState(){
    setupListener();
  }
  @override
  void dispose() {
    bloc.setStatus("unavailable");
    positionStream?.cancel();
    super.dispose();
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    var locationOptions = LocationOptions(accuracy: LocationAccuracy.bestForNavigation, distanceFilter: 10);
    positionStream = location.getPositionStream(locationOptions).listen((Position currentLocation) {
      var point =  LatLng(currentLocation.latitude, currentLocation.longitude);
      markers.clear();
      bloc.setStatus("available");
      bloc.updateDriverLocation(currentLocation.latitude, currentLocation.longitude);
      setState(() {
        markers.add(Marker(
          markerId: MarkerId(currentLocation.toString()),
          position: point,
          infoWindow: InfoWindow(title: 'Current Location'),
        ));
      });
      controller.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(target: point, zoom: 17)));

    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      drawer: DriverDetailDrawer(),
      appBar: buildAppBar(context, "Home",
          isSearchView: false, showHome: true, elevation: 0.0),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            markers: markers,
            initialCameraPosition: DriverAvailablePage._kGooglePlex,
          ),
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      "Waiting for delivery requests",
                      style: heading1(),
                    ),
                    SizedBox(
                      width: 18,
                      child: TyperAnimatedTextKit(
                        text: ['...'],
                        textStyle: heading1(),
                      ),
                    )
                  ],
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28.0),
                        child: Text(
                          "Click \"unavailable\" to stop receiving delivery requests",
                          style: greyHeading2(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      ButtonTheme(
                        minWidth: double.infinity,
                        height: 35.0,
                        child: RaisedButton(
                            onPressed: () => Navigator.pushNamedAndRemoveUntil(
                                context,
                                RoutePaths.Home,
                                (Route<dynamic> route) => false),
                            child: Text("Unavailable"),
                            shape: RoundedRectangleBorder(
                                borderRadius: new BorderRadius.circular(30.0)),
                            textColor: Colors.white,
                            color: Theme.of(context).primaryColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
