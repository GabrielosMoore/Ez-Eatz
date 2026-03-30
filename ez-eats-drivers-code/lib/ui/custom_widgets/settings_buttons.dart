import 'package:ezeatsdrivers/helper/styles.dart';
import 'package:flutter/material.dart';

class SettingsButton extends StatelessWidget {
  const SettingsButton({
    Key key,
    @required this.width,
    @required this.text,
    @required this.func,
  }) : super(key: key);

  final double width;
  final String text;
  final Function func;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: func,
      child: Container(
        height: 50.0,
        width: 350,
        margin: EdgeInsets.all(6.0),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey,
              blurRadius: 1.0, // has the effect of softening the shadow
              spreadRadius: .25, // has the effect of extending the shadow
              offset: Offset(
                0.250, // horizontal, move right 10
                0.250, // vertical, move down 10
              ),
            )
          ],
          borderRadius: BorderRadius.all(Radius.circular(20)),
          gradient: LinearGradient(colors: [Colors.white, Colors.white]),
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Text(
            this.text,
            style: text1(),
          ),
        ),
      ),
    );
    // return InkWell(
    //   //Migrated to inkwell because material button's min height is too large
    //   onTap: func,
    //   child: Row(
    //     mainAxisAlignment: MainAxisAlignment.start,
    //     crossAxisAlignment: CrossAxisAlignment.center,
    //     children: <Widget>[
    //       Text(
    //         this.text,
    //         textAlign: TextAlign.left,
    //         style: settingsButtonStyle(),
    //       ),
    //     ],
    //   ),
    // );
  }
}
