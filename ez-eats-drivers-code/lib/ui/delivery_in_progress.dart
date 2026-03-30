import 'package:ezeatsdrivers/bloc/delivery_in_progress_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'custom_widgets/application_bar.dart';

class DeliveryInProgress extends StatefulWidget {
  static final CameraPosition _trinidad = CameraPosition(
    target: LatLng(10.311067, -61.321206),
    zoom: 9,
  );

  @override
  _DeliveryInProgressState createState() => _DeliveryInProgressState();
}

class _DeliveryInProgressState extends State<DeliveryInProgress> {
  var bloc = new DeliveryInProgressBloc();

  @override
  void dispose() {
    bloc.dispose();
    super.dispose();
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: buildAppBar(context, "Home",
          isSearchView: false, showHome: true, elevation: 0.0),
      body: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical:8, horizontal:16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "Begin Route To",
                      style: heading2(),
                    ),
                    StreamBuilder<String>(
                        stream: bloc.name,
                        builder: (context, snapshot) {
                          return Text(
                            snapshot.hasData ? snapshot.data : "Unknown",
                            style: redHeading0(),
                          );
                        })
                  ],
                ),
              ),
              StreamBuilder<Set<Polyline>>(
                  stream: bloc.polyline,
                  builder: (context, polyline) {
                    return Expanded(
                      child: StreamBuilder<Set<Marker>>(
                        stream: bloc.markers,
                        builder: (context, markers) {
                          return GoogleMap(
                            initialCameraPosition: DeliveryInProgress._trinidad,
                            myLocationEnabled: true,
                            onMapCreated: (GoogleMapController controller){
                              bloc.setMapController(controller);
                            },
                            mapToolbarEnabled: true,
                            markers: markers.hasData? markers.data : {},
                            polylines: polyline.hasData ? polyline.data : {},
                            compassEnabled: true,
                            trafficEnabled: false,
                          );
                        }
                      ),
                    );
                  }),
            ],
          ),
          StreamBuilder(
              stream: bloc.orderConfirm,
              builder: (context, snapshot) {
                return Visibility(
                  visible: snapshot.hasData,
                  child: Container(
                    decoration: new BoxDecoration(color: Theme.of(context).backgroundColor),
                    width: double.infinity,
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  "Arrived At",
                                  style: heading1(),
                                ),
                                StreamBuilder<String>(
                                    stream: bloc.name,
                                    builder: (context, snapshot) {
                                      return Text(
                                        snapshot.hasData
                                            ? snapshot.data
                                            : "Unknown",
                                        style: heading2(),
                                      );
                                    })
                              ],
                            ),
                            Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15.0),
                              ),
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 16.0, horizontal: 24.0),
                                  child: StreamBuilder(
                                    stream: bloc.deliveries,
                                    builder: (context, snapshot) =>
                                        Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            if (snapshot.hasData)
                                              StreamBuilder(
                                                stream: bloc.orderName,
                                                builder: (context, snapshot) {
                                                  return Center(child: Text("Order #: "+(snapshot.hasData ? snapshot.data:""), style: redHeading0(),));
                                                }
                                              ),
                                              for (var item in snapshot.data)
                                                Card(
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(12.0),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment.start,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment.start,
                                                      children: <Widget>[
                                                        Expanded(
                                                          flex: 8,
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: <Widget>[
                                                              Column(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: <Widget>[
                                                                  Text(
                                                                    item.name,
                                                                    style:
                                                                        heading3(),
                                                                  ),
                                                                  Text(
                                                                    item.description,
                                                                    style: text2(),
                                                                  ),
                                                                  Padding(
                                                                    padding:
                                                                        const EdgeInsets
                                                                                .only(
                                                                            bottom:
                                                                                8.0),
                                                                    child: Text(
                                                                      item.location,
                                                                      style:
                                                                          text2(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              for (var index = 0;
                                                                  index <
                                                                      item.properties
                                                                          .length;
                                                                  index++)
                                                                Row(
                                                                  children: <
                                                                      Widget>[
                                                                    Expanded(
                                                                        flex: 1,
                                                                        child: Text(
                                                                          item.properties
                                                                                  .keys
                                                                                  .elementAt(index) +
                                                                              "\t\t",
                                                                          style:
                                                                              text2(),
                                                                        )),
                                                                    Expanded(
                                                                      flex: 3,
                                                                      child: Text(
                                                                        item.properties[item
                                                                            .properties
                                                                            .keys
                                                                            .elementAt(
                                                                                index)],
                                                                        style:
                                                                            text1(),
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                          Container(child: StreamBuilder(
                                            stream: bloc.userDetail,
                                            builder: (context, snapshot) {
                                              return Padding(
                                                padding: const EdgeInsets.all(12.0),
                                                child: !snapshot.hasData?Row() : Column(
                                                  mainAxisSize: MainAxisSize.max,
                                                  mainAxisAlignment: MainAxisAlignment.start,
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: <Widget>[
                                                    Text("User Address",style: heading4(),),
                                                    Padding(
                                                      padding: const EdgeInsets.symmetric(vertical:16.0),
                                                      child: Text(snapshot.data['name'],style: heading4(),),
                                                    ),
                                                    Text("${snapshot.data['street']}, ${snapshot.data['street2']}, ${snapshot.data['city']}",style: heading4(),),
                                                  ],
                                                ),
                                              );
                                            }
                                          ))
                                          ],
                                        ),
                                  )),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24.0),
                              child: Dismissible(
                                key: Key("qwerty"),
                                confirmDismiss:
                                    (DismissDirection direction) async {
                                  final bool res = await showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          title: Text(
                                            "Confirm",
                                            style: heading1(),
                                          ),
                                          content: Text(
                                              "Are you sure you collected all the items and they are correct?"),
                                          actions: <Widget>[
                                            FlatButton(
                                                onPressed: () async {
                                                  if (await bloc.confirm()){
                                                    Navigator.of(context).pop(false);
                                                  }
                                                },
                                                child:
                                                    const Text("Yes, Confirm")),
                                            FlatButton(
                                              onPressed: () => {Navigator.of(context).pop(false),},
                                              child: const Text("NO, Cancel"),
                                            )
                                          ],
                                        );
                                      });
                                  return res;
                                },
                                child: Container(
                                  color: Colors.red,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: <Widget>[Text("<<< Swipe to proceed",style: whiteHeading4(),),],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          StreamBuilder(
              stream: bloc.userConfirm,
              builder: (context, snapshot) {
                return Visibility(
                  visible: snapshot.hasData,
                  child: Container(
                    decoration: new BoxDecoration(color: Theme.of(context).backgroundColor),
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16.0, horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical:24.0),
                            child: Text(
                              "Arrived!",
                              style: heading0(),
                            ),
                          ),
                          StreamBuilder<String>(
                              stream: bloc.name,
                              builder: (context, name) {
                                return StreamBuilder<String>(
                                  stream: bloc.phone,
                                  builder: (context, phone) {
                                    return Card(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25.0),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(22.0),
                                        child: Column(
                                          children: <Widget>[
                                            Row(children: <Widget>[
                                              Expanded(child: Text("Name",style: heading4(),)),
                                              Expanded(flex:3, child: Text(name.hasData? name.data : "Unknown"))
                                            ],),
                                            SizedBox(height: 20,),
                                            Row(children: <Widget>[
                                              Expanded(child: Text("Contact #",style: heading4(),)),
                                              Expanded(flex:3, child: Text(phone.hasData? phone.data : "Unknown"))
                                            ],),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                );
                              }),
                          Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: SizedBox(
                              width: 200,
                              child: Image.asset(
                                'assets/images/delivered_img.png',
                                fit: BoxFit.scaleDown,
                              ),
                            ),
                          ),
                          Dismissible(
                            key: Key("qwertyuiop"),
                            confirmDismiss:
                                (DismissDirection direction) async {
                              final bool res = await showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text(
                                        "Confirm",
                                        style: heading1(),
                                      ),
                                      content: Text(
                                          "Are you sure you collected all the items and they are correct?"),
                                      actions: <Widget>[
                                        FlatButton(
                                            onPressed: () async {
                                              if (await bloc.confirm()){
                                                Navigator.of(context).pop(false);
                                                Navigator.pushNamedAndRemoveUntil(context, RoutePaths.Home, (Route<dynamic> route) => false);
                                              }
                                            },
                                            child:
                                            const Text("Yes, Confirm")),
                                        FlatButton(
                                          onPressed: () => {Navigator.of(context).pop(false),},
                                          child: const Text("NO, Cancel"),
                                        )
                                      ],
                                    );
                                  });
                              return res;
                            },
                            child: Container(
                              color: Colors.red,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: <Widget>[Text("<<< Swipe to complete delivery",style: whiteHeading4(),),],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
        ],
      ),
    );
  }

}
