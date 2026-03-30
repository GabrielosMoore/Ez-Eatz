import 'package:ezeatsdrivers/bloc/login_bloc.dart';
import 'package:ezeatsdrivers/helper/app_contstants.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:ezeatsdrivers/ui/custom_widgets/fullpage_loading.dart';
import 'package:flutter/material.dart';
import 'package:flushbar/flushbar.dart';
import 'custom_widgets/application_bar.dart';
import 'custom_widgets/form_input_field.dart';

class LoginView extends StatefulWidget {
  @override
  _LoginViewState createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  var _loginBloc;

  _LoginViewState(){
    this._loginBloc = LoginBloc();

    _loginBloc.loginController.stream.listen((success)=>{
      Api.instance.validateDriver().then((res)=>{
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
      backgroundColor: Theme.of(context).backgroundColor,
      appBar: buildAppBar(context, "", isSearchView: false, showHome: false, elevation: 0.0),
      body: StreamBuilder<String>(
          stream: _loginBloc.processingController.stream,
          builder: (context, processingSnapshot) {
            return Stack(
              children: <Widget>[
                ListView(
                  children: <Widget>[
                    buildDroopingBar(),
                    buildSignInTextRow(),
                    Container(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 25.0, right: 25.0, top: 0.0, bottom: 0.0),
                        child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25.0),
                            ),
                            elevation: 10,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  left: 25.0, right: 25.0, top: 0.0, bottom: 0.0),
                              child: Column(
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
                            )),
                      ),
                    ),
                  ],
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