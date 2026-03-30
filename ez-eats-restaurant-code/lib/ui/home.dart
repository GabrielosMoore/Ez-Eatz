import 'dart:convert';

import 'package:ezeatsrestaurant/bloc/home_bloc.dart';
import 'package:ezeatsrestaurant/helper/app_contstants.dart';
import 'package:ezeatsrestaurant/helper/styles.dart';
import 'package:ezeatsrestaurant/models/sale_order.dart';
import 'package:ezeatsrestaurant/ui/custom_widgets/application_bar.dart';
import 'package:ezeatsrestaurant/ui/custom_widgets/drawer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final bloc = HomeBloc();
  var currentlyConfirming = false; //workaround for confirmdismiss being called twice

  @override
  void dispose() {
    bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      appBar:
          buildAppBar(context, "Home", isSearchView: false, showHome: false),
      drawer: RestaurantDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, RoutePaths.RestaurantOrder),
        child: Icon(Icons.add),
        backgroundColor: Colors.red,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          StreamBuilder<String>(
              stream: bloc.name,
              builder: (context, snapshot) {
                return Padding(
                  padding: const EdgeInsets.only(left:24.0, right: 24.0, top:24.0, bottom:3),
                  child: Text(
                    snapshot.hasData ? snapshot.data : "Unknown",
                    style: heading2(),
                  ),
                );
              }),
          Expanded(
            child: StreamBuilder<List<SaleOrder>>(
                stream: bloc.currentOrders,
                builder: (context, snapshot) {
                  return
                    snapshot.hasError && snapshot.error.toString()=="reloading"?
                        Center(child: CircularProgressIndicator(),):
                    !snapshot.hasData ?
                        Center(child: CircularProgressIndicator(),):
                    snapshot.data.length==0 ?
                        Text(
                          "No current orders",
                          style: text1(),
                        ):
                    StaggeredGridView.count(
                          padding: EdgeInsets.all(24.0),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 20,
                          crossAxisCount: 4,
                          shrinkWrap: true,
                          staggeredTiles: snapshot.data.map<StaggeredTile>((_) => StaggeredTile.fit(2)).toList(),
                          children: snapshot.data.map((saleOrder) => Dismissible(
                            key: Key(saleOrder.name),
                            confirmDismiss: (DismissDirection direction) async => await showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: Text("Confirm",style: heading1(),),
                                  content: Text("Is this order processed and awaiting delivery?"),
                                  actions: <Widget>[
                                    FlatButton(
                                      onPressed: () {Navigator.of(context).pop(false);},
                                      child: const Text("No, Cancel"),
                                    ),
                                    FlatButton(
                                        onPressed: () {
                                          bloc.processOrder(saleOrder).then((res){
                                          });
                                          Navigator.of(context).pop(true);
                                        },
                                        child: const Text("Yes, Confirm")
                                    ),
                                  ],
                                );
                              }),
                            child: Column(
                                mainAxisAlignment:MainAxisAlignment.start,
                                crossAxisAlignment:CrossAxisAlignment.center,
                                children: [
                                  Text(saleOrder.confirmTime,style: heading4(),),
                                  Card(
                                    child: Padding(
                                      padding:const EdgeInsets.all(8.0),
                                      child: Column(
                                        mainAxisAlignment:MainAxisAlignment.start,
                                        crossAxisAlignment:CrossAxisAlignment.start,
                                        children: <Widget>[
                                          for (var saleOrderLine in saleOrder.orderLines)
                                            Padding(
                                              padding:const EdgeInsets.only(bottom: 8.0),
                                              child: Row(
                                                mainAxisAlignment:MainAxisAlignment.center,
                                                crossAxisAlignment:CrossAxisAlignment.center,
                                                children: <Widget>[
                                                  Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal:8.0),
                                                    child: Image.memory(base64Decode(saleOrderLine.image)),
                                                  ),
                                                  Expanded(
                                                    flex: 6,
                                                    child: Column(
                                                      mainAxisAlignment: MainAxisAlignment.start,
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: <Widget>[
                                                        Text(saleOrderLine.name,style: heading4(),),
                                                        for (var key in saleOrderLine.attributes.keys)
                                                          Padding(
                                                            padding: const EdgeInsets.only(bottom: 2),
                                                            child: Text(saleOrderLine.attributes[key])
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(child: Text("x"+saleOrderLine.quantity.toInt().toString()),)
                                                ],
                                              ),
                                            ),
                                          Text("Order Number: ${saleOrder.name}",style:redHeading3(),),
                                          Text(saleOrder.recipient),
                                          Text(saleOrder.fullAddress)
                                        ],
                                      ),
                                    ),
                                  ),
                                ])
                          )).toList(),
                        );
                }),
          )
        ],
      ),
    );
  }
}
