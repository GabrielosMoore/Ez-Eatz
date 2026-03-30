import 'dart:async';

import 'package:ezeatsrestaurant/helper/api.dart';
import 'package:ezeatsrestaurant/helper/validator.dart';
import 'package:rxdart/rxdart.dart';

import 'base_bloc.dart';

class RestaurantBloc extends BaseBloc with Validators {
  final Api _api = Api.instance;

  StreamController _restNameController = BehaviorSubject<String>();
  StreamController _fullNameController = BehaviorSubject<String>();
  StreamController _phoneController = BehaviorSubject<String>();
  StreamController _addressOneController = BehaviorSubject<String>();
  StreamController _cityController = BehaviorSubject<String>();
  StreamController _orderController = BehaviorSubject<String>();
  StreamController _priceController = BehaviorSubject<String>();
  StreamController _createForm = BehaviorSubject<bool>();

  Stream<String> get name => _restNameController.stream;
  Stream<String> get fullName => _fullNameController.stream.transform(nameValidator);
  Stream<String> get phoneNumber => _phoneController.stream.transform(phoneValidator);
  Stream<String> get addressOne => _addressOneController.stream.transform(nameValidator);
  Stream<String> get city => _cityController.stream.transform(nameValidator);
  Stream<String> get order => _orderController.stream.transform(nameValidator);
  Stream<String> get price => _priceController.stream.transform(priceValidator);

  Stream<bool> get submitValidator => Observable.combineLatest6(fullName, price, phoneNumber, addressOne, city, order, (a,b,c,d,e,f) => true);

  Function(String) get fullNameChanged => _fullNameController.sink.add;
  Function(String) get priceChanged => _priceController.sink.add;
  Function(String) get phoneChanged => _phoneController.sink.add;
  Function(String) get addressOneChanged => _addressOneController.sink.add;
  Function(String) get cityChanged => _cityController.sink.add;
  Function(String) get orderChanged => _orderController.sink.add;

  RestaurantBloc(){
    _restNameController.sink.add(_api.user.name);
  }

  Future<bool> submit() async {
    String fullName = await _fullNameController.stream.first;
    String price = await _priceController.stream.first;
    String phone = await _phoneController.stream.first;
    String addressOne = await _addressOneController.stream.first;
    String city = await _cityController.stream.first;
    String order = await _orderController.stream.first;

    var res = await _api.sendRestaurantCustomOrder(fullName, price, phone, addressOne, city, order);
    return (res != null && res['status'] as bool);
  }

  @override
  void dispose() {
    _restNameController?.close();
    _fullNameController?.close();
    _priceController?.close();
    _phoneController?.close();
    _addressOneController?.close();
    _cityController?.close();
    _orderController?.close();
    _createForm?.close();
  }

}