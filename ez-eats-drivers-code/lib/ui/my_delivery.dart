import 'package:ezeatsdrivers/bloc/my_delivery_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:ezeatsdrivers/model/delivery_item.dart';
import 'package:ezeatsdrivers/model/sale_order.dart';
import 'package:flutter/material.dart';
import 'custom_widgets/application_bar.dart';

class MyDeliveries extends StatelessWidget {
  MyDeliveries({Key key}) : super(key: key);

  final MyDeliveryBloc bloc = MyDeliveryBloc();

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: buildAppBar(context, "My Deliveries",
          isSearchView: false, showHome: false, elevation: 0.0),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(vertical:12.0),
              child: Text("Pending Orders", style: heading3(),),
            ),
            StreamBuilder(
              stream: bloc.pendingOrders,
              builder: (context, snapshot)=> !snapshot.hasData ? CircularProgressIndicator():
                ListView(
                  shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: <Widget>[
                    for(SaleOrder so in snapshot.data)
                      Card(
                        child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            for(DeliveryModel item in so.saleOrderLine)
                              Padding(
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
                              InkWell(child: Text("See Details>>>", style: redText3(),), onTap: ()=> Navigator.pushNamedAndRemoveUntil(context, RoutePaths.DeliveryInProgress,  (Route<dynamic> route) => false),)
                          ],
                        ),
                      ),
                    ),

                  ],
                )

            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical:12.0),
              child:  Text("Delivered Orders",style: heading3(),),
            ),

            StreamBuilder(
              stream: bloc.deliveredOrders,
              builder: (context, snapshot)=> !snapshot.hasData ? CircularProgressIndicator():
                ListView(
                  shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: <Widget>[
                    for(SaleOrder so in snapshot.data)
                      Card(
                        child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            for(DeliveryModel item in so.saleOrderLine)
                              Padding(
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
                          ],
                        ),
                      ),
                    ),

                  ],
                )

            )
          ],
    ),
        ),
      ),
    );

  }
}
