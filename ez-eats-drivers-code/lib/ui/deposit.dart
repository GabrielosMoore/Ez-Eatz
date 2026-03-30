import 'dart:io';
import 'package:flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:ezeatsdrivers/bloc/deposit_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:ezeatsdrivers/model/sale_order.dart';
import 'package:intl/intl.dart';

import 'custom_widgets/application_bar.dart';

class Deposit extends StatefulWidget {

  final Map map;
  const Deposit(this.map);

  _DepositState createState() => _DepositState();
}

class _DepositState extends State<Deposit> {
  DepositBloc bloc = DepositBloc();
  var date;
  List<SaleOrder> orders;
  double total;

  @override
  void initState() {
    super.initState();
    this.date = widget.map["date"];
    this.orders = widget.map["data"];
    this.orders = this.orders.where((so)=> !so.depositAccepted).toList();
    this.total = 0;
    this.orders.forEach((curr) {total+=curr.total;});
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: buildAppBar(context, "Deposit"),
      body:
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[
                Text(date, style: heading2(),),
                for(SaleOrder saleOrder in orders)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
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
                          ]
                        ),
                      ),
                    ),
                SizedBox(height: 10,),
                Text("Total: "+  NumberFormat.simpleCurrency().format(total).toString(), style: heading2(),),
                Container(
                  width: double.infinity,
                  child:StreamBuilder<String>(
                    stream: bloc.image,
                    builder: (context, snapshot) {
                      return InkWell(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            FlatButton.icon(onPressed: null, icon: Icon(Icons.camera_enhance  , color: Colors.black,), label: Text('')),
                            !snapshot.hasData? Text("Please take a picture of the deposit slip") :
                            SizedBox(
                              width: MediaQuery.of(context).size.width / 3,
                              height: MediaQuery.of(context).size.height / 3,
                              child: Image.file(File(snapshot.data)),
                            )
                          ],
                        ),
                        onTap: () {
                          Navigator.pushNamed (context, RoutePaths.TakePicture).then((res){
                            bloc.imagePath(res);
                          });
                        },
                      );
                    }
                  )
                ),
                StreamBuilder(
                  stream: bloc.agree,
                  builder: (context, snapshot) {
                    return CheckboxListTile(
                      value: snapshot.hasData && snapshot.data,
                      onChanged:  bloc.tosState,
                      title: Text("I have deposited the correct amount of money"),
                    );
                  }
                ),
                StreamBuilder<bool>(
                  stream: bloc.submitValidator,
                  builder: (context, snapshot) {
                    return Visibility(
                      visible: (snapshot.hasData && snapshot.data),
                      child: Center(
                        child: RaisedButton(
                            onPressed: () async => await bloc.submit(orders) ? Flushbar(
                              message: "Deposit proof has been sent",
                              icon: Icon(
                                Icons.check,
                                size: 28,
                                color: Color(0xffff0000),
                              ),
                              leftBarIndicatorColor: Color(0xffff0000),
                              duration: Duration(seconds: 3),
                            ).show(context).then((then) async => {
                              Navigator.of(context).pop()
                            })  : null,
                            child: Padding(padding: EdgeInsets.symmetric(horizontal: 25), child: Text('Send')),
                            shape: RoundedRectangleBorder(
                            borderRadius: new BorderRadius.circular(30.0)),
                            textColor: Colors.white,
                            color: Theme.of(context).primaryColor
                        ),
                      ),
                    );
                  },
                )
               ],
            ),
            ),
          ),
        );
  }
}
