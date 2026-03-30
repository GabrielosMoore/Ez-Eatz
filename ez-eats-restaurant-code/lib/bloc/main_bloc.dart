import 'dart:async';
import 'package:ezeatsrestaurant/bloc/base_bloc.dart';
import 'package:ezeatsrestaurant/helper/api.dart';
import 'package:ezeatsrestaurant/helper/shared_preferences.dart';

class MainBloc extends BaseBloc{
  Api _api = Api.instance;
  StreamController _authenticatedController = StreamController<String>();

  Stream<String> get authStatus => _authenticatedController.stream;

  MainBloc()  {
    getAuthStatus();
  }

  void getAuthStatus() async{
    String token = await CustomSharedPreferences().getLoginToken();
    if (token.isEmpty){
      _authenticatedController.sink.addError("Token not valid");
      return;
    }

    bool validSession =  await _api.authenticateSession(token);
    if (validSession) {
      var validRest = await _api.validateRestaurant();
      if (validRest!=null && validRest['status']) {
        _authenticatedController.sink.add("authenticated and valid");
        return;
      }
    }
    _authenticatedController.sink.addError("Invalid restaurant");
  }



  @override
  void dispose() {
    _authenticatedController?.close();
  }


}