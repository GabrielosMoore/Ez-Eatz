import 'package:ezeatsdrivers/model/user.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:flutter/material.dart';

import 'custom_widgets/application_bar.dart';
import 'custom_widgets/clickable_avatar.dart';
import 'custom_widgets/form_input_field.dart';

class ProfileView extends StatefulWidget {
  ProfileView({Key key}) : super(key: key);

  _ProfileViewState createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    User user = Api.instance.customUser;
    return Scaffold(
backgroundColor: const Color(0xFFF2F2F2),
      appBar: buildAppBar(context, "Profile Information"),
      body: Form(
        key: _formKey,
        child: ListView(
          // mainAxisSize: MainAxisSize.max,
          children: <Widget>[
            SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ClickableAvatar(
                  user: user,
                ),
              ],
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 0.0, horizontal: 24.0),
              child: Column(
                children: <Widget>[
                  FormInputField(
                    header: "Full Name",
                    hint: "Enter your full name",
                    initial: user.name??"",
                  ),
                  FormInputField(
                    header: "Email Address",
                    hint: "Enter your email",
                    initial: user.username??"",
                    keyboardType: TextInputType.emailAddress,
                    validate: (value) {
                      if (value.isEmpty) {
                        return 'Email Address is required.';
                      }
                      // This is just a regular expression for email addresses
                      String p = "[a-zA-Z0-9\+\.\_\%\-\+]{1,256}" +
                          "\\@" +
                          "[a-zA-Z0-9][a-zA-Z0-9\\-]{0,64}" +
                          "(" +
                          "\\." +
                          "[a-zA-Z0-9][a-zA-Z0-9\\-]{0,25}" +
                          ")+";
                      RegExp regExp = new RegExp(p);

                      if (regExp.hasMatch(value)) {
                        // So, the email is valid
                        return null;
                      }
                      return 'Email is not valid';
                    },
                    onSave: (value) {
                      user.username = value;
                    },
                  ),
                  FormInputField(
                    header: "Mobile Number",
                    hint: "Enter your mobile number",
                    initial: user.phone??"",
                    keyboardType: TextInputType.phone,
                    validate: (value) {
                      if (value.isEmpty) {
                        return 'Mobile number is required.';
                      }
                      return null;
                    },
                    onSave: (value) {
                      user.phone = value;
                    },
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }
}
