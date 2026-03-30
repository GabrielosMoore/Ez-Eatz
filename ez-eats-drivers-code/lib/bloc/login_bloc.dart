import 'dart:async';
import 'package:ezeatsdrivers/bloc/base_bloc.dart';
import 'package:ezeatsdrivers/helper/validator.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:ezeatsdrivers/services/shared_preferences.dart';
import 'package:rxdart/rxdart.dart';

class LoginBloc extends BaseBloc with Validators {
  final Api _api = Api.instance;

  StreamController _emailController = BehaviorSubject<String>();
  StreamController _passwordController = BehaviorSubject<String>();
  StreamController loginController = StreamController<String>();
  StreamController processingController = StreamController<String>();

  Stream<String> get email => _emailController.stream.transform(emailValidator);
  Stream<String> get password => _passwordController.stream.transform(passwordValidator);

  Function(String) get emailChanged => _emailController.sink.add;
  Function(String) get passwordChanged => _passwordController.sink.add;

  Stream<bool> get submitValidator => Observable.combineLatest2(email, password, (eml, pas) => true);

  Future<void> authenticate(ctx) async{
    //Switch state to logging in... Once I have a valid string. It doesn't matter what the string is
    processingController.add("loading");

    //Get the last email and password from the stream
    var lastEmail = await email.first;
    var lastPass = await password.first;

    //Attempt authentication
    var loginSuccess = await _api.authenticate(lastEmail, lastPass);

    //Toggle loading state... Using add error so hasData returns false and overlay is hidden
    processingController.addError("Done");

    if (loginSuccess){
      CustomSharedPreferences().setLoginToken(_api.getSessionId());

      loginController.sink.add("Success");
    } else {
      loginController.sink.addError("Invalid Credentials");
    }
  }

  @override
  void dispose() {
    _emailController?.close();
    _passwordController?.close();
    loginController?.close();
    processingController?.close();
  }

}