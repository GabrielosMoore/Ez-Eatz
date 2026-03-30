import 'package:ezeatsrestaurant/bloc/login_bloc.dart';
import 'package:ezeatsrestaurant/helper/api.dart';
import 'package:ezeatsrestaurant/helper/app_contstants.dart';
import 'package:ezeatsrestaurant/helper/shared_preferences.dart';
import 'package:flushbar/flushbar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'custom_widgets/application_bar.dart';
import 'custom_widgets/form_input_field.dart';
import 'custom_widgets/fullpage_loading.dart';


class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  var _loginBloc;

  _LoginPageState(){
    this._loginBloc = LoginBloc();

    _loginBloc.loginController.stream.listen((success)=>{
      Api.instance.validateRestaurant().then((res)=>{
        if(res!=null ){
          if (res['status']){
            setState(() {
              Navigator.pushNamedAndRemoveUntil(context, RoutePaths.Home, (Route<dynamic> route) => false);
            })
          } else {
            showFlushbar(context, "You are not allowed to access this application!")
          }

        } else {
          showFlushbar(context, "An error has occurred. Check your internet connection and try again")
        }
      })
    },onError: (error)=>{
      showFlushbar(this.context, "Invalid Credentials!")
    });

//

  }

  Flushbar<Object> showFlushbar(BuildContext context, String error) => Flushbar(
    message: error,
    icon: Icon(
      Icons.error_outline,
      size: 28,
      color: Color(0xffff0000),
    ),
    leftBarIndicatorColor: Color(0xffff0000),
    duration: Duration(seconds: 3),
  )
    ..show(context);

  Column buildDroopingBar() => Column(
    children: <Widget>[
      Stack(
        alignment: AlignmentDirectional.center,
        children: <Widget>[
          Image.asset(
            'assets/images/signup-semicircle.webp',
            fit: BoxFit.cover,
          ),
          Material(
              type: MaterialType.transparency,
              child: Text(
                "Sign In",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 22),
              )
          )
        ],
      ),
    ],
  );

  Padding buildSignInTextRow() => Padding(
    padding:
    const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(
          'Sign in to your account',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Color(0xffaaaaaa),
          ),
        ),
      ],
    ),
  );

  @override
  void dispose() {
    super.dispose();
    _loginBloc?.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: buildAppBar(context, "Sign In", isSearchView: false, showHome: false, elevation: 0.0),
        backgroundColor: Theme.of(context).backgroundColor,
        body: StreamBuilder<String>(
            stream: _loginBloc.processingController.stream,
            builder: (context, processingSnapshot) {
              return Stack(
                children: <Widget>[
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 50),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            SizedBox(height: 32.0),
                            StreamBuilder<String>(
                                stream: _loginBloc.email,
                                builder: (context, snapshot) => FormInputField(
                                  header: "Email Address",
                                  hint: "Enter your email",
                                  obscure: false,
                                  onChanged: _loginBloc.emailChanged,
                                  errorText: snapshot.error,
                                )
                            ),
                            StreamBuilder<String>(
                                stream: _loginBloc.password,
                                builder: (context, snapshot) => FormInputField(
                                  header: "Password",
                                  hint: "Enter your password",
                                  obscure: true,
                                  onChanged: _loginBloc.passwordChanged,
                                  errorText: snapshot.error,
                                )
                            ),

                            Padding(
                              padding: const EdgeInsets.symmetric(vertical:15.0),
                              child: StreamBuilder<bool>(
                                stream: _loginBloc.submitValidator,
                                builder: (context, snapshot) =>
                                    ButtonTheme(
                                      minWidth: double.infinity,
                                      height: 35.0,
                                      child: RaisedButton(
                                          onPressed: snapshot.hasData ?  () async => _loginBloc.authenticate(context) : null,
                                          child: Text("Login"),
                                          shape: RoundedRectangleBorder(borderRadius: new BorderRadius.circular(30.0)),
                                          textColor: Colors.white,
                                          color: Theme.of(context).primaryColor
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ),
                  Visibility(
                    visible: processingSnapshot.hasData,
                    child: FullPageLoading(text: "Starting your engines",),
                  )
                ],
              );
            }
        )
    );
  }
}