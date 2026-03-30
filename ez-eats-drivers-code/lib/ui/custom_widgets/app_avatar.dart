import 'package:ezeatsdrivers/model/user.dart';
import 'package:flutter/material.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    Key key,
    @required this.user,
  }) : super(key: key);

  final User user;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: user.getImage(context),
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState != ConnectionState.done)
          return CircularProgressIndicator();
        // still loading
        if (snapshot.hasData &&
            snapshot.connectionState == ConnectionState.done)
          return CircleAvatar(
              radius: 40.0,
              backgroundColor: Colors.red,
              backgroundImage: snapshot.data,
            );
        return CircularProgressIndicator();
      },
    );
  }
}
