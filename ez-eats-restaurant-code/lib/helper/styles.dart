import 'package:flutter/material.dart';

TextStyle cardTitleStyle() => TextStyle(fontSize: 17, fontWeight: FontWeight.bold);
TextStyle cardSubtitleStyle() => TextStyle(fontSize: 14);
TextStyle drawerTextStyles() => TextStyle(fontSize: 18, color: Colors.white);
// Color themeRed() => Color(0xffff0000);
Color themeDarkRed() => Colors.red[900];
Color themeWhite() => Colors.white;

//Headings are bold
TextStyle heading0() => TextStyle(fontSize: 24, fontWeight: FontWeight.bold);
TextStyle redHeading0() => TextStyle(fontSize: 24, fontWeight: FontWeight.bold,color: Colors.red);
TextStyle heading1() => TextStyle(fontSize: 20, fontWeight: FontWeight.bold);
TextStyle heading2() => TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
TextStyle greyHeading2() => TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]);
TextStyle redHeading2() => TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red);
TextStyle heading3() => TextStyle(fontSize: 16, fontWeight: FontWeight.bold,);
TextStyle redHeading3() => TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red);
TextStyle heading4() => TextStyle(fontSize: 12, fontWeight: FontWeight.bold);
TextStyle redHeading4() => TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red);
TextStyle whiteHeading4() => TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white);

//Texts aren't bold
TextStyle text1() => TextStyle(fontSize: 16);
TextStyle text2() => TextStyle(fontSize: 12);
TextStyle text3() => TextStyle(fontSize: 9);
TextStyle redText3() => TextStyle(fontSize: 9, color: Colors.red);

SizedBox settingsAddressSpacing() => SizedBox(height: 4,);
SizedBox settingsButtonSpacing() => SizedBox(height: 2,);

ThemeData appTheme = ThemeData(
        // Define the default brightness and colors.
        // brightness: Brightness.light,
        primaryColor: Color(0xffff0000),
        accentColor: Colors.red[900],
        backgroundColor:  Color(0xFFF2F2F2),
        // Define the default font family.
        fontFamily: 'Montserrat',

        // Define the default TextTheme. Use this to specify the default
        // text styling for headlines, titles, bodies of text, and more.
        textTheme: TextTheme(
          headline: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
          title: TextStyle(fontSize: 36.0, fontStyle: FontStyle.italic),
          subhead: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold),
          subtitle: TextStyle(fontSize: 12.0),
          // body1: TextStyle(fontSize: 14.0, fontFamily: 'Hind'),
        )
      );