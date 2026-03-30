import 'dart:convert';
import 'package:badges/badges.dart';
import 'package:ezeatsdrivers/model/user.dart';
import 'package:ezeatsdrivers/services/api.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_avatar.dart';

class ClickableAvatar extends StatefulWidget {
  const ClickableAvatar({
    Key key,
    @required this.user,
  }) : super(key: key);

  final User user;

  @override
  _ClickableAvatarState createState() => _ClickableAvatarState();
}

class _ClickableAvatarState extends State<ClickableAvatar> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      child: Container(
        child: Padding(
          padding: EdgeInsets.all(10),
          child: Badge(
            badgeContent: Text(
              '+',
              style: TextStyle(color: Colors.white),
            ),
            position: BadgePosition.bottomRight(bottom: 0, right: 0),
            child: AppAvatar(user: widget.user),
          ),
        ),
      ),
      onTap: () =>
          _optionsDialogBox(context)
//          Navigator.push(context, SlideLeftRoute(page: LoadAvatar())),
    );
  }

  Future<void> _optionsDialogBox(BuildContext context) {
    return showDialog(context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: new SingleChildScrollView(
              child: new ListBody(
                children: <Widget>[
                  GestureDetector(
                    child: new Text('Take a picture'),
                    onTap: openCamera,
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.0),
                  ),
                  GestureDetector(
                    child: new Text('Select from gallery'),
                    onTap: openGallery,
                  ),
                ],
              ),
            ),
          );
        });
  }

  openCamera() async {
    var picture = await ImagePicker.pickImage(
      source: ImageSource.camera,
    );

    var imageBytes = picture.readAsBytesSync();
    setState(() {
      widget.user.imageBase64 = base64.encode(imageBytes);
    });
    Api.instance.setUserDetails(widget.user).then((_)=>{});
  }

  openGallery() async {
    var picture = await ImagePicker.pickImage(
      source: ImageSource.camera,
    );

    var imageBytes = picture.readAsBytesSync();
    setState(() {
      widget.user.imageBase64 = base64.encode(imageBytes);
    });
    Api.instance.setUserDetails(widget.user).then((_)=>{});
  }
}
