import 'package:ezeatsdrivers/bloc/earnings_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:ezeatsdrivers/model/sale_order.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'custom_widgets/application_bar.dart';

class Earnings extends StatefulWidget {
  Earnings({Key key}) : super(key: key);

  _EarningsState createState() => _EarningsState();
}

class _EarningsState extends State<Earnings> {
  final bloc = EarningsBloc();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: buildAppBar(context, "Earnings"),
      body: StreamBuilder(
        stream: bloc.earningsItems,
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
              for(var rec in snapshot.data)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical:24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children:[
                      Text(rec['date'], style: heading2(),),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text("Total verified earnings"),
                              ),
                              Text(NumberFormat.simpleCurrency()
                                  .format(rec['sum']).toString())
                            ],
                          )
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
