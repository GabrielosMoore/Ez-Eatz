import 'package:ezeatsdrivers/bloc/delivery_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:flutter/material.dart';
import 'custom_widgets/application_bar.dart';

class DeliveryRequestPage extends StatefulWidget {
  final int deliveryOrderId;

  const DeliveryRequestPage(this.deliveryOrderId);

  @override
  _DeliveryRequestPageState createState() => _DeliveryRequestPageState();
}

class _DeliveryRequestPageState extends State<DeliveryRequestPage> {
  final deliveryBloc = DeliveryBloc();

  var res;

  final _scaffoldKey = new GlobalKey<ScaffoldState>();

  bool forceContinue=false;

  @override
  Widget build(BuildContext context) {
     return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: buildAppBar(context, "Delivery Request",
          isSearchView: false, showHome: true, elevation: 0.0),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  "Delivery Request!",
                  style: redHeading0(),
                ),
              ],
            ),
            Expanded(
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15.0),
                ),
                child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 16.0, horizontal: 24.0),
                    child: StreamBuilder(
                      stream: deliveryBloc.deliveries,
                      builder: (context, snapshot) => SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if(snapshot.hasData)
                              for (var item in snapshot.data)
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Expanded(
                                        flex: 8,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  item.name,
                                                  style: heading3(),
                                                ),
                                                Text(
                                                  item.description,
                                                  style: text2(),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets.only(
                                                      bottom: 8.0),
                                                  child: Text(
                                                    item.location,
                                                    style: text2(),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            for (var index = 0;
                                                index < item.properties.length;
                                                index++)
                                              Row(
                                                children: <Widget>[
                                                  Expanded(
                                                      flex: 1,
                                                      child: Text(
                                                        item.properties.keys
                                                                .elementAt(
                                                                    index) +
                                                            "\t\t",
                                                        style: text2(),
                                                      )),
                                                  Expanded(
                                                    flex: 3,
                                                    child: Text(
                                                      item.properties[item
                                                          .properties.keys
                                                          .elementAt(index)],
                                                      style: text1(),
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

                            Text("User Address:",style: heading3(),),
                            Text(deliveryBloc.address,style: heading3())
                          ],
                        ),
                      ),
                    )),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                ButtonTheme(
                  height: 35.0,
                  minWidth: 120,
                  child: RaisedButton(
                      onPressed: () async => {
                        if (await deliveryBloc.acceptOrder(widget.deliveryOrderId)){
                         Navigator.pushNamedAndRemoveUntil(context, RoutePaths.DeliveryInProgress,  (Route<dynamic> route) => false)
                        } else {
                          _scaffoldKey.currentState.showSnackBar(SnackBar(content: Text('The order has been accepted already!')))
                        }
                      },
                      child: Text("Accept"),
                      shape: RoundedRectangleBorder(
                          borderRadius: new BorderRadius.circular(30.0)),
                      textColor: Colors.white,
                      color: Theme.of(context).primaryColor),
                ),
                ButtonTheme(
                  height: 35.0,
                  minWidth: 120,
                  child: RaisedButton(
                      onPressed: () =>{
                        deliveryBloc.rejectOrder(widget.deliveryOrderId),
                        Navigator.pushNamedAndRemoveUntil(context, RoutePaths.Available,  (Route<dynamic> route) => false)
                      },
                      child: Text("Reject"),
                      shape: RoundedRectangleBorder(
                          borderRadius: new BorderRadius.circular(30.0)),
                      textColor: Colors.red,
                      color: Theme.of(context).backgroundColor),
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }
}
