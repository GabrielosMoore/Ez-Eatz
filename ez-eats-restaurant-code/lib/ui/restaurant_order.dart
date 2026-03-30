import 'dart:convert';

import 'package:ezeatsrestaurant/bloc/archive_bloc.dart';
import 'package:ezeatsrestaurant/bloc/restaurant_bloc.dart';
import 'package:ezeatsrestaurant/helper/styles.dart';
import 'package:ezeatsrestaurant/models/sale_order.dart';
import 'package:ezeatsrestaurant/ui/custom_widgets/application_bar.dart';
import 'package:flushbar/flushbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'custom_widgets/form_input_field.dart';

class RestaurantOrderPage extends StatefulWidget {
  @override
  _RestaurantOrderPageState createState() => _RestaurantOrderPageState();
}

class _RestaurantOrderPageState extends State<RestaurantOrderPage> {
  final bloc = RestaurantBloc();

  @override
  void dispose() {
    bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).backgroundColor,
      floatingActionButton: StreamBuilder<bool>(
        stream: bloc.submitValidator,
        builder: (context, snapshot) {
          return FloatingActionButton(
            onPressed: () async => (snapshot.hasData && snapshot.data) ?
            await bloc.submit() ? Flushbar(
              message: "Your order has been sent and a driver has been alerted",
              icon: Icon(
                Icons.check,
                size: 28,
                color: Color(0xffff0000),
              ),
              leftBarIndicatorColor: Color(0xffff0000),
              duration: Duration(seconds: 3),
            ).show(context).then((then) async => {
              Navigator.of(context).pop()
            }) : null : null,
            child: Icon(Icons.check),
            backgroundColor: (snapshot.hasData && snapshot.data)? Colors.red : Colors.grey,
          );
        }
      ),
      appBar: buildAppBar(context, "Send Delivery Request",
          isSearchView: false, showHome: false),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              StreamBuilder<String>(
                  stream: bloc.name,
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.hasData ? snapshot.data : "Unknown",
                      style: heading2(),
                    );
                  }),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          StreamBuilder<String>(
                            stream: bloc.fullName,
                            builder: (context, snapshot) {
                              return FormInputField(
                                header: "Full Name",
                                hint: "Recipient's first name",
                                obscure: false,
                                onChanged: bloc.fullNameChanged,
                                errorText: snapshot.error,
                              );
                            }
                          ),
                          StreamBuilder<String>(
                              stream: bloc.addressOne,
                              builder: (context, snapshot) {
                                return FormInputField(
                                  header: "Address Line 1",
                                  hint: "Recipient's street address",
                                  obscure: false,
                                  onChanged: bloc.addressOneChanged,
                                  errorText: snapshot.error,
                                );
                              }
                          ),
                          StreamBuilder<String>(
                              stream: bloc.order,
                              builder: (context, snapshot) {
                                return FormInputField(
                                  header: "Order Number",
                                  hint: "Your order number",
                                  obscure: false,
                                  onChanged: bloc.orderChanged,
                                  errorText: snapshot.error,
                                );
                              }
                          ),
                        ],
                      )
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          StreamBuilder<String>(
                              stream: bloc.phoneNumber,
                              builder: (context, snapshot) {
                                return FormInputField(
                                  header: "Phone Number",
                                  hint: "Recipient's phone number",
                                  obscure: false,
                                  keyboardType: TextInputType.phone,
                                  onChanged: bloc.phoneChanged,
                                  errorText: snapshot.error,
                                );
                              }
                          ),
                          StreamBuilder<String>(
                              stream: bloc.city,
                              builder: (context, snapshot) {
                                return FormInputField(
                                  header: "City",
                                  hint: "Recipient's city",
                                  obscure: false,
                                  onChanged: bloc.cityChanged,
                                  errorText: snapshot.error,
                                );
                              }
                          ),
                          StreamBuilder<String>(
                              stream: bloc.price,
                              builder: (context, snapshot) {
                                return FormInputField(
                                  header: "Price",
                                  hint: "Order price",
                                  obscure: false,
                                  onChanged: bloc.priceChanged,
                                  keyboardType: TextInputType.number,
                                  errorText: snapshot.error,
                                );
                              }
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
