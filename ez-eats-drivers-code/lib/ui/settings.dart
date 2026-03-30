import 'package:ezeatsdrivers/model/user.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:ezeatsdrivers/ui/profile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'custom_widgets/application_bar.dart';
import 'custom_widgets/page_transitions.dart';
import 'custom_widgets/settings_avatar.dart';
import 'custom_widgets/settings_buttons.dart';

class SettingsView extends StatefulWidget {
  SettingsView({Key key}) : super(key: key);

  @override
  _SettingsViewState createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {


  @override
  Widget build(BuildContext context) {
    User user = Api.instance.customUser;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: buildAppBar(context, "Settings", showHome: false),
      body: ListView(children: <Widget>[
        SettingsAvatar(
          user: user,
        ),
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SettingsButton(
                width: width,
                text: "Profile Information",
                func: () => Navigator.push(
                  context,
                  SlideLeftRoute(
                    page: ProfileView(),
                  ),
                ),
              ),
              // SwitchListTile(
              //   value: _value2,
              //   onChanged: _onChanged2,
              //   title: Text(
              //     'Allow Notifications',
              //     style: settingsNameStyle(),
              //   ),
              // )
            ],
          ),
        )
      ]),
    );
  }
}
