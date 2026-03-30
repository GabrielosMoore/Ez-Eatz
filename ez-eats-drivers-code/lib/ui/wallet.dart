import 'package:ezeatsdrivers/bloc/wallet_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:ezeatsdrivers/model/sale_order.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'custom_widgets/application_bar.dart';

class MyWallet extends StatefulWidget {
  MyWallet({Key key}) : super(key: key);

  _MyWalletState createState() => _MyWalletState();
}

class _MyWalletState extends State<MyWallet> {
  final bloc = WalletBloc();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: buildAppBar(context, "Wallet"),
      body: StreamBuilder(
        stream: bloc.walletItems,
        builder: (context, snapshot)=>Padding(
          padding: const EdgeInsets.symmetric(horizontal:24.0),
          child: !snapshot.hasData ? Center(
            child:  CircularProgressIndicator()
          ) :
          snapshot.data.length==0? Center(
            child: Text("No items in wallet"),
          ) :
          ListView(
            shrinkWrap: true,
            children: <Widget>[
              for(var so in snapshot.data.keys)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical:24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children:[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(so, style: heading2(),),
                          (snapshot.data[so] as List).every((o) => (o as SaleOrder).depositAccepted) ?
                          FlatButton.icon(
                            icon: Icon(Icons.check, color: Colors.lightGreen,), //`Icon` to display
                            label: Text(''), //`Text
                            onPressed: (){},// ` to display
                          ) :
                          FlatButton.icon(
                            icon: Icon(Icons.attach_money), //`Icon` to display
                            label: Text('Deposit'), //`Text` to display
                            onPressed: () {
                              var map = {"date":so, "data":snapshot.data[so]};
                              Navigator.pushNamed(context, RoutePaths.Deposit, arguments: map);
                            },
                          ),
                        ],
                      ),
                      for(SaleOrder saleOrder in snapshot.data[so])
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: ExpansionTile(
                              title: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                        mainAxisAlignment: MainAxisAlignment.start,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children:[
                                          for (var item in saleOrder.saleOrderLine)
                                            Padding(
                                              padding: const EdgeInsets.symmetric(vertical:2.0),
                                              child: Text(item.name, style: heading4(), overflow: TextOverflow.ellipsis,),
                                            )
                                    ]),
                                  ),
                                  Text(NumberFormat.simpleCurrency()
                                      .format(saleOrder.total).toString()),
                                ],
                              ),
                              children: <Widget>[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text("Item cost"),
                                    ),
                                    Text(NumberFormat.simpleCurrency()
                                        .format(saleOrder.itemTotal).toString()),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Expanded(
                                      child: Text("Delivery cost"),
                                    ),
                                    Text(NumberFormat.simpleCurrency()
                                        .format(saleOrder.delivery).toString()),
                                  ],
                                )
                              ],
                            ),
                          ),
                        )
                    ],
                  ),
                ),
            ],
          ),
        ),
      )
    );
  }
}
