import 'package:flutter/material.dart';

AppBar buildAppBar(BuildContext context, String title,
    {bool isSearchView = false, bool showHome = true, TabBar bottom, elevation = 4.0, Function onOkPress}) {
  return AppBar(
    title: Text(title),
    // backgroundColor: themeRed(),
    bottom: bottom,
    elevation: elevation,
    actions: <Widget>[
      if (isSearchView)
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
              onTap: () => {}, //On tap go to search f
              child: Icon(Icons.search)),
        ),
      if (showHome)
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () async {  },
            child: Icon(Icons.home),
          ),
        ),
      if (onOkPress != null)
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () async {
              onOkPress();
            },
            child: Icon(Icons.done),
          ),
        )
    ],
  );
}
