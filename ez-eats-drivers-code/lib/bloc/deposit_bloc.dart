import 'dart:async';
import 'dart:convert';

import 'package:ezeatsdrivers/bloc/base_bloc.dart';
import 'package:ezeatsdrivers/model/sale_order.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:rxdart/rxdart.dart';
import 'dart:io';

class DepositBloc extends BaseBloc {
  Api _api = Api.instance;

  StreamController _imagePathController = BehaviorSubject<String>();
  StreamController _tosController = BehaviorSubject<bool>();

  Stream<String> get image => _imagePathController.stream;
  Stream<bool> get agree => _tosController.stream;

  Function(String) get imagePath => (s){
    _imagePathController.sink.add(s);
  };

  Function(bool) get tosState => _tosController.sink.add;

  Stream<bool> get submitValidator => Observable.combineLatest2(image, agree,
      (String img, bool agr) {
        return img.isNotEmpty && agr;
      });


  @override
  void dispose() {
    _imagePathController?.close();
    _tosController?.close();
  }

  submit(List<SaleOrder> orders) async {
      var orderIds = orders.map((so) => so.id).toList();
      String imgLocation = await image.first;
      File imgFile = File(imgLocation);
      var bytes = imgFile.readAsBytesSync();
      var encoded = base64Encode(bytes);
      var res = await _api.setSaleOrderProof(orderIds,encoded);
      return res;
  }

  validate() async {
    return (await image.first).isNotEmpty;
  }

}
