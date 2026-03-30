import 'dart:async';
import 'package:ezeatsdrivers/bloc/base_bloc.dart';
import 'package:ezeatsdrivers/model/delivery_item.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class DeliveryInProgressBloc extends BaseBloc {
  final Api _api = Api.instance;

  StreamController _nameController = BehaviorSubject<String>();
  StreamController _phoneController = BehaviorSubject<String>();
  StreamController _polylineController = BehaviorSubject<Set<Polyline>>();
  StreamController _orderCollectController = BehaviorSubject();
  StreamController _userCollectController = BehaviorSubject();
  StreamController _itemController = BehaviorSubject<List<dynamic>>();
  StreamController _orderController = BehaviorSubject();
  StreamController _deliverController = BehaviorSubject<bool>();
  StreamController _markerController = BehaviorSubject<Set<Marker>>();
  StreamController _saleOrderName  = BehaviorSubject();
  StreamController _userDetailController  = BehaviorSubject();

  var routeData;

  GoogleMapController mapController;

  Sink get orderNumber => _orderController.sink;
  Stream get deliveries => _itemController.stream;
  Stream get orderAcceptance => _deliverController.stream;
  Stream get markers => _markerController.stream;

  Stream get name => _nameController.stream;
  Stream get phone => _phoneController.stream;
  Stream get orderName => _saleOrderName.stream;
  Stream get polyline => _polylineController.stream;
  Stream get orderConfirm => _orderCollectController.stream;
  Stream get userConfirm => _userCollectController.stream;
  Stream get userDetail => _userDetailController.stream;

  StreamSubscription<Position> positionStream;

  LatLng destinationLatLng;
  var showNotif = false;
  var location = new Geolocator();
  var partnerId = -1;
  var collectIds = [];
  var saleOrder;
  var saleOrderLineIds;
  var nameAndDescription;
  var nameOnly;
  var descriptionOnly;
  var saleOrderName;
  List list = List();

  DeliveryInProgressBloc() {
    loadRoute();

    var locationOptions = LocationOptions(accuracy: LocationAccuracy.bestForNavigation, distanceFilter: 30);
    positionStream = location
        .getPositionStream(locationOptions)
        .listen((Position currentLocation) {
      setStatus("engaged");
      updateDriverLocation(currentLocation.latitude, currentLocation.longitude);
      if(mapController!=null){
        mapController.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
                target: LatLng(currentLocation.latitude, currentLocation.longitude), zoom: 16.5),
          ),
        );
      }
      if (destinationLatLng != null) {
        location
            .distanceBetween(
                currentLocation.latitude,
                currentLocation.longitude,
                destinationLatLng.latitude,
                destinationLatLng.longitude)
            .then((dist) async => {
              print(dist),
                  if (dist < 60 && !showNotif)
                    {
                      showNotif = true,
                      if (partnerId > 0)
                        {
                          _orderCollectController.sink
                              .add("show order collection")
                        }
                      else
                        {
                          _userCollectController.sink
                              .add("show user collection")
                        }
                    }
                });
      }
    });
  }
  void setStatus(String status) {
    _api.setDriverStatus(status).then((_) => {});
  }

  @override
  void dispose() {
    _nameController?.close();
    _polylineController?.close();
    _orderCollectController?.close();
    _userCollectController?.close();
    _phoneController?.close();
    _saleOrderName?.close();
    _itemController?.close();
    _userDetailController?.close();
    _orderController?.close();
    _deliverController?.close();
    _markerController?.close();
    positionStream?.cancel();
  }

  void updateDriverLocation(double latitude, double longitude) {
    _api.updateDriverLocation(latitude, longitude);
  }

  void loadRoute() async {
    routeData = await _api.getMyRoute();
    var latLngList = List<LatLng>();
    collectIds = routeData['pickup_ids'];

    saleOrderLineIds = await _api.getSaleOrderLineIdDetails(routeData['pickup_ids']);
    list.clear();
    for (var x in saleOrderLineIds) {
      nameAndDescription = x['name'];
      nameOnly = nameAndDescription.split('(')[0];
      descriptionOnly = "";
      if (nameAndDescription.contains(")")) {
        descriptionOnly = nameAndDescription.split('(')[1].replaceAll(")", "");
      }
      list.add(DeliveryModel(
          x['id'], x['product_id'][0], nameOnly, descriptionOnly, "", {
        "Qty": x['product_uom_qty'].toInt().toString(),
        "Price:":
            NumberFormat.simpleCurrency().format(x['price_total']).toString()
      }));
    }
    _itemController.sink.add(list);

    if (routeData['status']) {
      _userDetailController.sink.add(routeData['recipient_address']);
      _saleOrderName.sink.add(routeData['order_name']);
      _nameController.sink.add(routeData['name']);
      _phoneController.sink.add(routeData['phone'] is bool ? "" : routeData['phone']);
      for (var coords in routeData['points']) {
        latLngList.add(LatLng(coords[0], coords[1]));
      }
      partnerId = routeData['partner_id'];
      destinationLatLng =LatLng(routeData['end_coords'][0], routeData['end_coords'][1]);
      latLngList.add(destinationLatLng);

      _markerController.sink.add(<Marker>[
        Marker(
          markerId: MarkerId("Destination"),
          position: destinationLatLng,
        )
      ].toSet());

      var pLine = Set<Polyline>();
      pLine.add(Polyline(
          polylineId: PolylineId(latLngList.toString()),
          points: latLngList,
          color: Colors.blue,
          width: 3));
      _polylineController.sink.add(pLine);
      showNotif = false;
    }
  }
  confirm() async{
    if (partnerId<0){
      //then i'm doing a dropoff to user
      var res  = await _api.confirmDelivery();
      if (res!=null && res['status']){
        print(res);
        _orderCollectController.sink.addError("hide order collection");
        _userCollectController.sink.addError("hide user collection");
        showNotif = false;
        return true;
      }
    } else {
      var res = await _api.confirmPickup(routeData['pickup_ids']);
      if (res!=null && res['status']){
        loadRoute();
        _orderCollectController.sink.addError("hide order collection");
        _userCollectController.sink.addError("hide user collection");
        showNotif = false;
        return true;
      }
    }
    return false;
  }

  void setMapController(GoogleMapController controller) {
    this.mapController = controller;
  }

}
