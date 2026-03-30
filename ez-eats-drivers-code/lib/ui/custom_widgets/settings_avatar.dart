
import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:ezeatsdrivers/model/user.dart';
import 'package:ezeatsdrivers/ui/custom_widgets/settings_address.dart';
import 'package:flutter/material.dart';

import 'clickable_avatar.dart';

class SettingsAvatar extends StatelessWidget {
  const SettingsAvatar({
    Key key,
    @required this.user,
  }) : super(key: key);

  final User user;

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Row(
        children: <Widget>[
          ClickableAvatar(user: user),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(
                  height: 30,
                ),
                SettingAddressLine(
                  text: user.name,
                  style: heading1(),
                ),
                settingsAddressSpacing(),
                SettingAddressLine(
                  text: user.address,
                  style: text1(),
                ),
                settingsAddressSpacing(),
                SettingAddressLine(
                  text: user.phone,
                  style: text1(),
                ),
                settingsAddressSpacing(),
                SettingAddressLine(
                  text: user.username,
                  style: text1(),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
