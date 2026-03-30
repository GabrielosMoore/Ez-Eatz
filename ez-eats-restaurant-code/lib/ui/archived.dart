import 'dart:convert';

import 'package:ezeatsrestaurant/bloc/archive_bloc.dart';
import 'package:ezeatsrestaurant/helper/styles.dart';
import 'package:ezeatsrestaurant/models/sale_order.dart';
import 'package:ezeatsrestaurant/ui/custom_widgets/application_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class ArchivedPage extends StatefulWidget {
  @override
  _ArchivedPageState createState() => _ArchivedPageState();
}

class _ArchivedPageState extends State<ArchivedPage> {
  final bloc = ArchiveBloc();

  @override
  void dispose() {
    bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: buildAppBar(context, "Archived Orders", isSearchView: false, showHome: false  ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          StreamBuilder<String>(
              stream: bloc.name,
              builder: (context, snapshot) {
                return Padding(
                  padding: const EdgeInsets.only(left:24.0, right: 24.0, top:24.0),
                  child: Text(
                    snapshot.hasData ? snapshot.data : "Unknown",
                    style: heading2(),
                  ),
                );
              }),
          Expanded(
            child: StreamBuilder<List<SaleOrder>>(
                stream: bloc.archivedOrders,
                builder: (context, snapshot) {
                  return snapshot.hasError &&
                          snapshot.error.toString() == "reloading"
                      ? Center(
                          child: CircularProgressIndicator(),
                        )
                      : !snapshot.hasData
                          ? Center(
                              child: CircularProgressIndicator(),
                            )
                          : snapshot.data.length == 0
                              ? Text(
                                  "No archived orders",
                                  style: text1(),
                                )
                              : StaggeredGridView.count(
                                  padding: EdgeInsets.all(12.0),
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 20,
                                  crossAxisCount: 4,
                                  shrinkWrap: true,
                                  staggeredTiles: snapshot.data.map<StaggeredTile>((_) => StaggeredTile.fit(2)).toList(),

                                  children: snapshot.data
                                      .map((saleOrder) => Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: [
                                                Text(
                                                  saleOrder.orderLines[0]
                                                      .confirmTime,
                                                  style: heading4(),
                                                ),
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
                                              ]))
                                      .toList(),
                                );
                }),
          )
        ],
      ),
    );
  }
}
